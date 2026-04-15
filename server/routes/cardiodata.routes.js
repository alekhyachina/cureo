const express = require('express');
const { spawn } = require('child_process');
const testCardioRouter = express.Router();
const CardioData = require('../models/cardiodata');
const User = require('../models/user');
const authCardio = require('../middlewares/authCardio');


testCardioRouter.post("/api/cardiodata", authCardio, async (req, res) => {
  const userId = req.user.id; 
  try {
    const { age,
      height,
      weight,
      gender,
      ap_hi,
      ap_lo,
      cholesterol,
      gluc,
      smoke,
      alco,
      activ
    } = req.body;

    let newCardioData = new CardioData({
      userId,
      age,
      height,
      weight,
      gender,
      ap_hi,
      ap_lo,
      cholesterol,
      gluc,
      smoke,
      alco,
      activ
    })
    
    newCardioData = await newCardioData.save();

    
    await User.findByIdAndUpdate(userId, { $push: { userCardioPredictionData: newCardioData._id } });

    res.status(200).json({ message: 'Form data submitted successfully!', data: newCardioData })

    
  } catch (error) {
    res.status(500).json({ error: error.message });
  }

});

// End point for view cardio results
testCardioRouter.post('/cardio-report-list', authCardio, async (req, res) => {
  const userId = req.user.id; 

  try {
    const user = await User.findById(userId).populate({
      path: 'userCardioPredictionData',
      options: { sort: { createdAt: -1 } }, 
    });

    const cardioDataList = user.userCardioPredictionData;

    res.json({
      cardioDataList, 
      userName: user.fullName, 
    });
  } catch (error) {
    console.error('Error fetching cardio data:', error);
    res.status(500).json({ error: 'Error fetching cardio data' });
  }
});

// Endpoint to delete a specific Cardio Report
testCardioRouter.delete('/delete-cardio-report/:reportId', authCardio, async (req, res) => {
  const reportId = req.params.reportId; 
  const userId = req.user.id; 

  try {
    
    const user = await User.findById(userId).populate('userCardioPredictionData');

    if (!user) {
      return res.status(404).json({ error: 'User not found.' });
    }

    let reportIndex = -1; 
    
    for (let i = 0; i < user.userCardioPredictionData.length; i++) {
      const currentData = user.userCardioPredictionData[i];
      if (currentData._id.toString() === reportId) {
        reportIndex = i;
        break; 
      }
    }

    if (reportIndex === -1) {
      return res.status(404).json({ error: 'Report not found for this user.' });
    }

    user.userCardioPredictionData.splice(reportIndex, 1);
    await user.save(); 

    const deletedReport = await CardioData.findByIdAndDelete(reportId);

    if (!deletedReport) {
      return res.status(404).json({ error: 'Cardio report not found in the database.' });
    }
    res.json({ message: 'Report deleted successfully.' });

  } catch (error) {
    console.error('Error deleting cardio report:', error);
    res.status(500).json({ error: 'Error deleting cardio report.' });
  }
});

// End point for view cardio card
testCardioRouter.post('/view-cardio-card', authCardio, async (req, res) => {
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

    try {
      const cardiodata = await CardioData.findById(latestCardioDataId)
      res.json({
        cardiodata,
        userName: user.fullName 
      });
    } catch (error) {
      res.status(500).json({ error: 'Error fetching the latest cardio data' });
    }
  } catch (error) {
    res.status(500).json({ error: 'Error fetching the user-id' });
  }
});


testCardioRouter.post('/chatbot-health', authCardio, async (req, res) => {
  const { message } = req.body;
  const userId = req.user.id; 

  try {
    const [latestCardioData, user, lungUser] = await Promise.all([
      CardioData.findOne({ userId }).sort({ createdAt: -1 }),
      User.findById(userId).populate({
        path: 'userDiaPredictionData',
        options: { sort: { createdAt: -1 }, limit: 1 }
      }),
      User.findById(userId).populate({
        path: 'userLungPredictionData',
        options: { sort: { createdAt: -1 }, limit: 1 }
      })
    ]);

    const latestDiaData = user?.userDiaPredictionData?.[0];
    const latestLungData = lungUser?.userLungPredictionData?.[0];

    const prompt = `
User message: ${message}

Cardio Health Data:
${latestCardioData ? `
- Age: ${latestCardioData.age}
- Height: ${latestCardioData.height}
- Weight: ${latestCardioData.weight}
- Blood Pressure: ${latestCardioData.ap_hi}/${latestCardioData.ap_lo}
- Cholesterol Level: ${latestCardioData.cholesterol}
- Glucose Level: ${latestCardioData.gluc}
- Smokes: ${latestCardioData.smoke ? 'Yes' : 'No'}
- Drinks Alcohol: ${latestCardioData.alco ? 'Yes' : 'No'}
- Physically Active: ${latestCardioData.activ ? 'Yes' : 'No'}
- Predicted Risk: ${latestCardioData.predictionResult || '0.0'} (${latestCardioData.predictedProbability || 'N/A'})
` : `No recent cardio data available.`}

Diabetes Data:
${latestDiaData ? `
- Gender: ${latestDiaData.gender}
- Symptoms: 
  - Polyuria: ${latestDiaData.polyuria}, 
  - Polydipsia: ${latestDiaData.polydipsia}, 
  - Sudden Weight Loss: ${latestDiaData.sudden_weight_loss}, 
  - Weakness: ${latestDiaData.weakness}, 
  - Polyphagia: ${latestDiaData.polyphagia}, 
  - Genital Thrush: ${latestDiaData.genital_thrush}, 
  - Visual Blurring: ${latestDiaData.visual_blurring}, 
  - Itching: ${latestDiaData.itching}, 
  - Irritability: ${latestDiaData.irritability}, 
  - Delayed Healing: ${latestDiaData.delayed_healing}, 
  - Partial Paresis: ${latestDiaData.partial_paresis}, 
  - Muscle Stiffness: ${latestDiaData.muscle_stiffness}, 
  - Alopecia: ${latestDiaData.alopecia}, 
  - Obesity: ${latestDiaData.obesity},
  - Predicted Risk: ${latestDiaData.predictionResult || '0.0'} (${latestDiaData.predictedProbability || 'N/A'})
` : `No recent diabetes data available.`}

Lung Health Data:
${latestLungData ? `
- Gender: ${latestLungData.gender}
- Age: ${latestLungData.age}
- Symptoms: 
  - Smoking: ${latestLungData.smoking}, 
  - Yellow Fingers: ${latestLungData.yellow_fingers}, 
  - Anxiety: ${latestLungData.anxiety}, 
  - Peer Pressure: ${latestLungData.peer_pressure}, 
  - Chronic Disease: ${latestLungData.chronic_disease}, 
  - Fatigue: ${latestLungData.fatigue}, 
  - Allergy: ${latestLungData.allergy}, 
  - Wheezing: ${latestLungData.wheezing}, 
  - Alcohol: ${latestLungData.alcohol}, 
  - Coughing: ${latestLungData.coughing}, 
  - Shortness of Breath: ${latestLungData.shortness_of_breath}, 
  - Swallowing Difficulty: ${latestLungData.swallowing_difficulty}, 
  - Chest Pain: ${latestLungData.chest_pain},
  - Predicted Risk: ${latestLungData.predictionResult || '0.0'} (${latestLungData.predictedProbability || 'N/A'})
` : `No recent lung data available.`}

Provide personalized, data-driven health advice based on all three conditions.
`.trim();

    const pythonProcess = spawn('python', ['G:\\projects\\cureo\\server\\mlmodels\\chatbot\\chatbot.py']);

    let responseData = '';
    pythonProcess.stdout.on('data', (data) => {
      responseData += data.toString();
    });

    pythonProcess.stderr.on('data', (data) => {
      console.error(`Python Error:\n${data.toString()}`);
    });

    pythonProcess.on('close', (code) => {
      if (code === 0) {
        return res.status(200).json({ reply: responseData.trim() });
      } else {
        return res.status(500).json({ reply: 'Python script failed to run properly.' });
      }
    });

    pythonProcess.stdin.write(JSON.stringify({ message: prompt }));
    pythonProcess.stdin.end();

  } catch (error) {
    console.error("Server Error in /chatbot-health:", error.message);
    return res.status(500).json({ reply: 'Internal server error.' });
  }
});


module.exports = testCardioRouter;
