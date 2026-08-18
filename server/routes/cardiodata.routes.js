const express = require('express');
const { spawn } = require('child_process');
const path = require('path');
const testCardioRouter = express.Router();
const CardioData = require('../models/cardiodata');
const User = require('../models/user');
const authCardio = require('../middlewares/authCardio');


testCardioRouter.post("/api/cardiodata", authCardio, async (req, res, next) => {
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
    // Delegate to the global error handler, which maps Mongoose
    // ValidationError to 400. Returning 500 here made the UI report
    // the user's own input mistake as a server fault.
    next(error);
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


// chatbot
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
User: ${message}

Cardio: R=${latestCardioData?.predictionResult || "NA"}, P=${latestCardioData?.predictedProbability || "NA"}, BP=${latestCardioData ? `${latestCardioData.ap_hi}/${latestCardioData.ap_lo}` : "NA"}, Chol=${latestCardioData?.cholesterol || "NA"}, Smoke=${latestCardioData?.smoke ? "Y" : "N"}, Active=${latestCardioData?.activ ? "Y" : "N"}

Diabetes: R=${latestDiaData?.predictionResult || "NA"}, P=${latestDiaData?.predictedProbability || "NA"}

Lung: R=${latestLungData?.predictionResult || "NA"}, P=${latestLungData?.predictedProbability || "NA"}, Smoke=${latestLungData?.smoking ? "Y" : "N"}
`;

    res.setHeader('Content-Type', 'text/plain');
    res.setHeader('Transfer-Encoding', 'chunked');

    const ollamaRes = await fetch("http://localhost:11434/api/generate", {
      method: "POST",
      headers: {
        "Content-Type": "application/json"
      },
      body: JSON.stringify({
        model: "cureo-fast", 
        prompt,
        stream: true,
        keep_alive: "5m",
        options: {
          temperature: 0.3,
          top_p: 0.9,
          num_predict: 100
        }
      })
    });

    const reader = ollamaRes.body.getReader();
    const decoder = new TextDecoder();

    while (true) {
      const { done, value } = await reader.read();
      if (done) break;

      const chunk = decoder.decode(value);
      const lines = chunk.split("\n").filter(Boolean);

      for (const line of lines) {
        try {
          const parsed = JSON.parse(line);
          if (parsed.response) {
            res.write(parsed.response); 
          }
        } catch (e) {}
      }
    }

    res.end();

  } catch (error) {
    console.error("Streaming Error:", error);
    res.status(500).end();
  }
});

module.exports = testCardioRouter;
