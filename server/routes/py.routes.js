const { exec } = require('child_process');
const express = require('express');
const path = require('path');
const pyRouter = express.Router();
const authPy = require('../middlewares/authPy');
const CardioData = require('../models/cardiodata');
const DiaData = require('../models/diadata');
const LungData = require('../models/lungdata');
const User = require('../models/user');

const pathToCardioScript = path.join('G:\\projects\\cureo\\server\\mlmodels\\cardiovascular\\scripts', 'predict.py');

// Route to handle cardio prediction requests
pyRouter.post('/cardio-predict', authPy, async (req, res) => {
  const userId = req.user.id; 
  try {
    const user = await User.findById(userId).populate({
      path: 'userCardioPredictionData',
      options: { sort: { createdAt: -1 }, limit: 1 },
    });
    if (!user || user.userCardioPredictionData.length === 0) {
      return res.status(404).json({ error: 'No cardio data found for this user.' });
    }
    const latestCardioDataId = user.userCardioPredictionData[0]._id;

    const command = `python ${pathToCardioScript} ${latestCardioDataId}`;

    const URI = process.env.URI;

    const options = {
      env: { ...process.env, PYTHONIOENCODING: 'utf-8', URI }
    };

    exec(command, options, async (error, stdout, stderr) => {
      if (error) {
        return res.status(500).send({ error: 'Error executing Python script' });
      }

      if (stderr) {
        return res.status(500).send({ error: 'Python script error' });
      }

      try {
        const result = JSON.parse(stdout);

        const updatedCardioData = await CardioData.findByIdAndUpdate(
          latestCardioDataId,
          {
            predictionResult: result.predicted_class, 
            predictedProbability: result.predicted_probability 
          },
          { new: true } 
        );

        if (!updatedCardioData) {
          return res.status(404).json({ error: 'No cardio data found to update' });
        }
        
        res.json({
          updatedCardioData, 
          userName: user.fullName 
        });
       

      } catch (parseError) {
        console.error(`Error parsing Python script output: ${parseError.message}`);
        res.status(500).send({ error: 'Failed to parse prediction result' });
      }
    });
  } catch (error) {
    res.status(500).json({ error: 'Error fetching the latest cardio data' });
  }
});

// Route to handle diabetes prediction requests
const pathToDiaScript = path.join('G:\\projects\\cureo\\server\\mlmodels\\diabetes\\scripts', 'predict.py');
pyRouter.post('/dia-predict', authPy, async (req, res) => {
  const userId = req.user.id;  
  try {
    
    const user = await User.findById(userId).populate({
      path: 'userDiaPredictionData',
      options: { sort: { createdAt: -1 }, limit: 1 }, // Sort by latest entry (newest first)
    });

   
    if (!user || user.userDiaPredictionData.length === 0) {
      return res.status(404).json({ error: 'No Diabetes data found for this user.' });
    }

   
    const latestDiaDataId = user.userDiaPredictionData[0]._id;

    
   
    const command = `python ${pathToDiaScript} ${latestDiaDataId}`;

    const URI = process.env.URI;

    const options = {
      env: { ...process.env, PYTHONIOENCODING: 'utf-8', URI }
    };

    
    exec(command, options, async (error, stdout, stderr) => {
      if (error) {
        return res.status(500).send({ error: 'Error executing Python script' });
      }

      if (stderr) {
        return res.status(500).send({ error: 'Python script error' });
      }

      try {
        
        const result = JSON.parse(stdout);

        
        const updatedDiaData = await DiaData.findByIdAndUpdate(
          latestDiaDataId,
          {
            predictionResult: result.predicted_class, // Update the result (e.g., "Diabetes")
            predictedProbability: result.predicted_probability // Update the predicted probability (e.g., "85.5%")
          },
          { new: true } 
        );
        
        if (!updatedDiaData) {
          return res.status(404).json({ error: 'No dia data found to update' });
        }
        
        res.json({
          updatedDiaData,  
          userName: user.fullName 
        });
        

      } catch (parseError) {
        console.error(`Error parsing Python script output: ${parseError.message}`);
        res.status(500).send({ error: 'Failed to parse prediction result' });
      }
    });
  } catch (error) {
    res.status(500).json({ error: 'Error fetching the latest diabetes data' });
  }
});

// Route to handle lung prediction requests
const pathToLungScript = path.join('G:\\projects\\cureo\\server\\mlmodels\\lung\\scripts', 'predict.py');
pyRouter.post('/lung-predict',authPy ,async (req, res) => {
  const userId = req.user.id; 
  
  try {
    
    const user = await User.findById(userId).populate({
      path: 'userLungPredictionData',
      options: { sort: { createdAt: -1 }, limit: 1 },
    });
    
    if (!user || user.userLungPredictionData.length === 0) {
      return res.status(404).json({ error: 'No Lung data found for this user.' });
    }
    
    const latestLungDataId = user.userLungPredictionData[0]._id;
    
    const command = `python ${pathToLungScript} ${latestLungDataId}`;
    const URI = process.env.URI;
    const options = {
      env: { ...process.env, PYTHONIOENCODING: 'utf-8', URI }
    };
    
    exec(command, options, async (error, stdout, stderr) => {
      if (error) {
        return res.status(500).send({ error: 'Error executing Python script' });
      }
      if (stderr) {
        return res.status(500).send({ error: 'Python script error' });
      }
      try {
        
        const result = JSON.parse(stdout);

        
        const updatedLungData = await LungData.findByIdAndUpdate(
          latestLungDataId,
          {
            predictionResult: result.predicted_class, // Update the result (e.g., "Lung Cancer Risk")
            predictedProbability: result.predicted_probability // Update the predicted probability (e.g., "85.5%")
          },
          { new: true }
        );
        
        if (!updatedLungData) {
          return res.status(404).json({ error: 'No lung data found to update' });
        }
        
        res.json({
          updatedLungData, 
          userName: user.fullName 
        });
      } catch (parseError) {
        console.error(`Error parsing Python script output: ${parseError.message}`);
        res.status(500).send({ error: 'Failed to parse prediction result' });
      }
    });
  } catch (error) {
    res.status(500).json({ error: 'Error fetching the latest lung data' });
  }
});


pyRouter.post('/view-cardio-report', authPy, async (req, res) => {
  const { reportId } = req.body; // Extract reportId from the request body

  if (!reportId) {
    return res.status(400).json({ error: 'Report ID is required.' });
  }

  try {
    const cardiodata = await CardioData.findById(reportId);
    if (!cardiodata) {
      return res.status(404).json({ error: 'Cardio data not found for the given Report ID.' });
    }

    const user = await User.findOne({ userCardioPredictionData: reportId });

    if (!user) {
      return res.status(404).json({ error: 'User not found for the given CardioData.' });
    }

    res.json({
      cardiodata,
      userName: user.fullName, 
    });
  } catch (error) {
    console.error('Error fetching cardio report:', error);
    res.status(500).json({ error: 'Error fetching the cardio report.' });
  }
});



pyRouter.post('/view-dia-report', authPy, async (req, res) => {
  const { reportId } = req.body; // Extract reportId from the request body

  if (!reportId) {
    return res.status(400).json({ error: 'Report ID is required.' });
  }

  try {
    
    const diadata = await DiaData.findById(reportId);

    
    if (!diadata) {
      return res.status(404).json({ error: 'Diabetes data not found for the given Report ID.' });
    }

    
    const user = await User.findOne({ userDiaPredictionData: reportId });

    if (!user) {
      return res.status(404).json({ error: 'User not found for the given CardioData.' });
    }

    
    res.json({
      diadata, 
      userName: user.fullName, 
    });
  } catch (error) {
    console.error('Error fetching cardio report:', error);
    res.status(500).json({ error: 'Error fetching the cardio report.' });
  }
});

// Endpoint for viewing lung report by reportId
pyRouter.post('/view-lung-report', authPy, async (req, res) => {
  const { reportId } = req.body; 

  if (!reportId) {
    return res.status(400).json({ error: 'Report ID is required.' });
  }

  try {
   
    const lungdata = await LungData.findById(reportId);

    
    if (!lungdata) {
      return res.status(404).json({ error: 'Lung data not found for the given Report ID.' });
    }

    
    const user = await User.findOne({ userLungPredictionData: reportId });

    if (!user) {
      return res.status(404).json({ error: 'User not found for the given Lung Data.' });
    }

    
    res.json({
      lungdata, 
      userName: user.fullName, 
    });
  } catch (error) {
    console.error('Error fetching lung report:', error);
    res.status(500).json({ error: 'Error fetching the lung report.' });
  }
});


pyRouter.post('/all-report-list', authPy, async (req, res) => {
  const userId = req.user.id; 
  

  try {
    const user1 = await User.findById(userId).populate({
      path: 'userCardioPredictionData',
      options: { sort: { createdAt: -1 } },
    });
    const user2 = await User.findById(userId).populate({
      path: 'userDiaPredictionData',
      options: { sort: { createdAt: -1 } }, 
    });
    const user3 = await User.findById(userId).populate({
      path: 'userLungPredictionData',
      options: { sort: { createdAt: -1 } },
    });

    const cardioDataList = user1.userCardioPredictionData;

    const diaDataList = user2.userDiaPredictionData;

    const lungDataList = user3.userLungPredictionData;

   
    res.json({
      cardioDataList, 
      diaDataList,
      lungDataList,
      userName: user1.fullName, 
    });
  } catch (error) {
    console.error('Error fetching chart data:', error);
    res.status(500).json({ error: 'Error fetching chart data' });
  }
});

module.exports = pyRouter;
