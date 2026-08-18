const express = require('express');
const testDiaRouter = express.Router();
const DiaData = require('../models/diadata');
const User = require('../models/user');
const authDia = require('../middlewares/authDia');

testDiaRouter.post('/api/diadata', authDia, async (req, res, next) => {
    const userId = req.user.id; 
    
    try {
        const { 
            age,
            gender,
            polyuria,
            polydipsia,
            sudden_weight_loss,
            weakness,
            polyphagia,
            genital_thrush,
            visual_blurring,
            itching,
            irritability,
            delayed_healing,
            partial_paresis,
            muscle_stiffness,
            alopecia,
            obesity
        } = req.body;

        let newDiaData = new DiaData({
            userId,
            age,
            gender,
            polyuria,
            polydipsia,
            sudden_weight_loss,
            weakness,
            polyphagia,
            genital_thrush,
            visual_blurring,
            itching,
            irritability,
            delayed_healing,
            partial_paresis,
            muscle_stiffness,
            alopecia,
            obesity
        })
        
        newDiaData = await newDiaData.save();

        
        await User.findByIdAndUpdate(userId, { $push: { userDiaPredictionData: newDiaData._id } });

        res.status(200).json({ message: 'Form data submitted successfully!', data: newDiaData })

    } catch (error) {
        // Delegate to the global error handler, which maps Mongoose
        // ValidationError to 400. Returning 500 here made the UI report
        // the user's own input mistake as a server fault.
        next(error);
    }

});

// End point for view dia results
testDiaRouter.post('/view-dia-card', authDia, async (req, res) => {
    const userId = req.user.id; 
    try {
      
      const user = await User.findById(userId).populate({
        path: 'userDiaPredictionData',
        options: { sort: { createdAt: -1 }, limit: 1 }, // Sort by latest entry (newest first)
      });
  
      if (!user || user.userDiaPredictionData.length === 0) {
        return res.status(404).json({ error: 'No diabetes data found for this user.' });
      }
  
      const latestDiaDataId = user.userDiaPredictionData[0]._id;
  
      try {
        // Retrieve the latest DiaData associated with the user
        const diadata = await DiaData.findById(latestDiaDataId)
        res.json({
          diadata, 
          userName: user.fullName 
        });
      } catch (error) {
        res.status(500).json({ error: 'Error fetching the latest diabetes data' });
      }
    } catch (error) {
      res.status(500).json({ error: 'Error fetching the user-id' });
    }
  });

// End point for view cardio results
testDiaRouter.post('/dia-report-list', authDia, async (req, res) => {
  const userId = req.user.id; // Access the userId from the authenticated token

  try {
    // Retrieve all CardioData associated with the user
    const user = await User.findById(userId).populate({
      path: 'userDiaPredictionData',
      options: { sort: { createdAt: -1 } }, // Sort by newest data first
    });

    // Extract all CardioData associated with the user
    const diaDataList = user.userDiaPredictionData;

    res.json({
      diaDataList, 
      userName: user.fullName, 
    });
  } catch (error) {
    console.error('Error fetching cardio data:', error);
    res.status(500).json({ error: 'Error fetching cardio data' });
  }
});

// Endpoint to delete a specific Cardio Report
testDiaRouter.delete('/delete-dia-report/:reportId', authDia, async (req, res) => {
  const reportId = req.params.reportId; 
  const userId = req.user.id; 
 
  try {
    const user = await User.findById(userId).populate('userDiaPredictionData');

    if (!user) {
      return res.status(404).json({ error: 'User not found.' });
    }

    let reportIndex = -1; 
    
    for (let i = 0; i < user.userDiaPredictionData.length; i++) {
      const currentData = user.userDiaPredictionData[i];
      if (currentData._id.toString() === reportId) {
        reportIndex = i;
        break; 
      }
    }
    if (reportIndex === -1) {
      return res.status(404).json({ error: 'Report not found for this user.' });
    }

   
    user.userDiaPredictionData.splice(reportIndex, 1);

    await user.save(); 

    
    const deletedReport = await DiaData.findByIdAndDelete(reportId);

    if (!deletedReport) {
      return res.status(404).json({ error: 'Diabetes report not found in the database.' });
    }

    
    res.json({ message: 'Report deleted successfully.' });
  } catch (error) {
    console.error('Error deleting diabetes report:', error);
    res.status(500).json({ error: 'Error deleting diabetes report.' });
  }
});

module.exports = testDiaRouter;
