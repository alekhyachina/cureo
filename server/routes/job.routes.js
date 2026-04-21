const express = require('express');
const jobRouter = express.Router();
const { Queue } = require('bullmq');
const IORedis = require('ioredis');

const connection = new IORedis({
  host: '127.0.0.1',
  port: 6379,
  maxRetriesPerRequest: null
});

const predictionQueue = new Queue('predictionQueue', { connection });


// Job Status
jobRouter.get('/job-status/:jobId', async (req, res) => {
  try {
    const job = await predictionQueue.getJob(req.params.jobId);

    if (!job) {
      return res.status(404).json({ status: 'not found' });
    }

    const state = await job.getState();

    res.json({
      jobId: job.id,
      state // waiting, active, completed, failed, delayed
    });

  } catch (err) {
    res.status(500).json({ error: 'Error fetching job status' });
  }
});


// Job Result
jobRouter.get('/job-result/:jobId', async (req, res) => {
  try {
    const job = await predictionQueue.getJob(req.params.jobId);

    if (!job) {
      return res.status(404).json({ error: 'Job not found' });
    }

    const state = await job.getState();

    if (state === 'failed') {
      return res.json({
        status: 'failed',
        error: job.failedReason
      });
    }

    if (state !== 'completed') {
      return res.json({
        status: state,
        message: 'Job not completed yet'
      });
    }

    res.json({
      status: 'completed',
      result: job.returnvalue
    });

  } catch (err) {
    res.status(500).json({ error: 'Error fetching job result' });
  }
});

module.exports = jobRouter;