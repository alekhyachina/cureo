const { exec } = require('child_process');
const express = require('express');
const path = require('path');
const pyRouter = express.Router();
const authPy = require('../middlewares/authPy');
const CardioData = require('../models/cardiodata');
const DiaData = require('../models/diadata');
const LungData = require('../models/lungdata');
const User = require('../models/user');
const predictionQueue = require('../queue/predictionQueue');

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

    const job = await predictionQueue.add(
      'prediction',
      {
        type: 'cardio',
        dataId: latestCardioDataId,
        // Stamped so /api/job-status and /api/job-result can verify the
        // caller owns the job. The worker destructures only { type, dataId },
        // so this extra key cannot affect prediction behaviour.
        userId
      },
      {
        attempts: 3, // retry 3 times
        backoff: {
          type: 'exponential',
          delay: 2000 // this is in ms, 2s → 4s → 8s
        },
        removeOnComplete: {
          age : 600 
        }, // clean success jobs after 10 minutes required for job-status
        removeOnFail: false // keep failed jobs for debugging
      }
    );

    res.json({
      message: "Cardio Prediction job queued successfully",
      jobId: job.id
    });
  } catch (error) {
    res.status(500).json({ error: 'Error fetching the latest cardio data' });
  }
});

// Route to handle diabetes prediction requests
pyRouter.post('/dia-predict', authPy, async (req, res) => {
  const userId = req.user.id;

  try {
    const user = await User.findById(userId).populate({
      path: 'userDiaPredictionData',
      options: { sort: { createdAt: -1 }, limit: 1 },
    });

    if (!user || user.userDiaPredictionData.length === 0) {
      return res.status(404).json({ error: 'No Diabetes data found' });
    }

    const latestDiaDataId = user.userDiaPredictionData[0]._id;

    const job = await predictionQueue.add(
      'prediction',
      {
        type: 'diabetes',
        dataId: latestDiaDataId,
        // Stamped so /api/job-status and /api/job-result can verify the
        // caller owns the job. The worker destructures only { type, dataId },
        // so this extra key cannot affect prediction behaviour.
        userId
      },
      {
        attempts: 3,
        backoff: { type: 'exponential', delay: 2000 },
        removeOnComplete: { age: 600 },
        removeOnFail: false
      }
    );

    res.json({
      message: "Diabetes prediction queued",
      jobId: job.id
    });

  } catch (error) {
    res.status(500).json({ error: 'Error fetching diabetes data' });
  }
});

// Route to handle lung prediction requests
pyRouter.post('/lung-predict', authPy, async (req, res) => {
  const userId = req.user.id;

  try {
    const user = await User.findById(userId).populate({
      path: 'userLungPredictionData',
      options: { sort: { createdAt: -1 }, limit: 1 },
    });

    if (!user || user.userLungPredictionData.length === 0) {
      return res.status(404).json({ error: 'No Lung data found' });
    }

    const latestLungDataId = user.userLungPredictionData[0]._id;

    const job = await predictionQueue.add(
      'prediction',
      {
        type: 'lung',
        dataId: latestLungDataId,
        // Stamped so /api/job-status and /api/job-result can verify the
        // caller owns the job. The worker destructures only { type, dataId },
        // so this extra key cannot affect prediction behaviour.
        userId
      },
      {
        attempts: 3,
        backoff: { type: 'exponential', delay: 2000 },
        removeOnComplete: { age: 600 },
        removeOnFail: false
      }
    );

    res.json({
      message: "Lung prediction queued",
      jobId: job.id
    });

  } catch (error) {
    res.status(500).json({ error: 'Error fetching lung data' });
  }
});

// Viewing Report

pyRouter.post('/view-cardio-report', authPy, async (req, res) => {
  const { reportId } = req.body;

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

    // The handler already resolved the owner but never compared it to the
    // caller, so any authenticated user could read anyone's clinical record —
    // and the response hands back the owner's real name alongside it. 404
    // rather than 403 so this does not confirm that a given id exists.
    // Ownership is derived from the User array rather than a `userId` column
    // because LungData has no such field, and the three routes stay symmetric.
    if (user._id.toString() !== req.user.id) {
      console.warn(`[authz] user ${req.user.id} attempted to read cardio report ${reportId} owned by ${user._id}`);
      return res.status(404).json({ error: 'Cardio report not found.' });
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
  const { reportId } = req.body;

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
      return res.status(404).json({ error: 'User not found for the given DiaData.' });
    }

    // See /view-cardio-report — same IDOR, same fix.
    if (user._id.toString() !== req.user.id) {
      console.warn(`[authz] user ${req.user.id} attempted to read diabetes report ${reportId} owned by ${user._id}`);
      return res.status(404).json({ error: 'Diabetes report not found.' });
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

    // See /view-cardio-report — same IDOR, same fix. Note this deliberately
    // does NOT use lungdata.userId: that field is absent from the LungData
    // schema, so comparing against it would 404 every lung report.
    if (user._id.toString() !== req.user.id) {
      console.warn(`[authz] user ${req.user.id} attempted to read lung report ${reportId} owned by ${user._id}`);
      return res.status(404).json({ error: 'Lung report not found.' });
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
