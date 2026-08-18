const express = require('express');
const testLungRouter = express.Router();
const LungData = require('../models/lungdata');
const User = require('../models/user');
const authLung = require('../middlewares/authLung');

testLungRouter.post('/api/lungdata',authLung, async (req, res, next) => {
    const userId = req.user.id; 
    try {
        const { 
            gender,
            age,
            smoking,
            yellow_fingers,
            anxiety,
            peer_pressure,
            chronic_disease,
            fatigue,
            allergy,
            wheezing,
            alcohol,
            coughing,
            shortness_of_breath,
            swallowing_difficulty,
            chest_pain
        } = req.body;

        let newLungData = new LungData({
            userId,
            gender,
            age,
            smoking,
            yellow_fingers,
            anxiety,
            peer_pressure,
            chronic_disease,
            fatigue,
            allergy,
            wheezing,
            alcohol,
            coughing,
            shortness_of_breath,
            swallowing_difficulty,
            chest_pain
        })
        
        newLungData = await newLungData.save();

        
        await User.findByIdAndUpdate(userId, { $push: { userLungPredictionData: newLungData._id } });

        res.status(200).json({ message: 'Form data submitted successfully!', data: newLungData })

    } catch (error) {
        // Delegate to the global error handler, which maps Mongoose
        // ValidationError to 400. Returning 500 here made the UI report
        // the user's own input mistake as a server fault.
        next(error);
    }
});

testLungRouter.post('/view-lung-card', authLung, async (req, res) => {
    const userId = req.user.id; 

    try {
      const user = await User.findById(userId).populate({
        path: 'userLungPredictionData',
        options: { sort: { createdAt: -1 }, limit: 1 },
      });
  
      if (!user || user.userLungPredictionData.length === 0) {
        return res.status(404).json({ error: 'No lung data found for this user.' });
      }
  
      const latestLungDataId = user.userLungPredictionData[0]._id;
  
      try {
        const lungdata = await LungData.findById(latestLungDataId)
        res.json({
          lungdata,
          userName: user.fullName
        });
      } catch (error) {
        res.status(500).json({ error: 'Error fetching the latest lung data' });
      }
    } catch (error) {
      res.status(500).json({ error: 'Error fetching the user-id' });
    }
  });


testLungRouter.post('/lung-report-list', authLung, async (req, res) => {
  const userId = req.user.id; // Access the userId from the authenticated token

  try {
    
    const user = await User.findById(userId).populate({
      path: 'userLungPredictionData',
      options: { sort: { createdAt: -1 } }, // Sort by newest data first
    });

  
    const lungDataList = user.userLungPredictionData;

   
    res.json({
      lungDataList,
      userName: user.fullName, 
    });
  } catch (error) {
    console.error('Error fetching lung data:', error);
    res.status(500).json({ error: 'Error fetching lung data' });
  }
});


testLungRouter.delete('/delete-lung-report/:reportId', authLung, async (req, res) => {
  const reportId = req.params.reportId; 
  const userId = req.user.id; 


  try {
   
    const user = await User.findById(userId).populate('userLungPredictionData');

    if (!user) {
      return res.status(404).json({ error: 'User not found.' });
    }

   
    let reportIndex = -1; 
    
    for (let i = 0; i < user.userLungPredictionData.length; i++) {
      const currentData = user.userLungPredictionData[i];
      if (currentData._id.toString() === reportId) {
        reportIndex = i;
        break;
      }
    }

    
    if (reportIndex === -1) {
      return res.status(404).json({ error: 'Report not found for this user.' });
    }

   
    user.userLungPredictionData.splice(reportIndex, 1);
    await user.save(); // Save the updated user data

   
    const deletedReport = await LungData.findByIdAndDelete(reportId);

    if (!deletedReport) {
      return res.status(404).json({ error: 'Lung report not found in the database.' });
    }

   
    res.json({ message: 'Report deleted successfully.' });
  } catch (error) {
    console.error('Error deleting lung report:', error);
    res.status(500).json({ error: 'Error deleting lung report.' });
  }
});

module.exports = testLungRouter;
