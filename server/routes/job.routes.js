const express = require('express');
const jobRouter = express.Router();
const authPy = require('../middlewares/authPy');

// Reuse the single shared Queue instance rather than constructing a second
// one with its own Redis connection, which is what this file used to do.
const predictionQueue = require('../queue/predictionQueue');

// Both routes were completely unauthenticated. BullMQ assigns sequential
// integer job ids by default (no custom jobId is passed at enqueue time), so
// anyone could walk 1, 2, 3... and read other people's disease-risk results —
// and, on failure, the raw Python stderr. Jobs now carry the submitting
// userId and both routes verify it.
//
// Jobs queued before this change carry no userId and will 404 for their own
// owner. That is deliberate and self-correcting: completed jobs age out after
// 600s and neither client ever fetches a historical job.
function ownsJob(job, req) {
  return Boolean(job.data && job.data.userId) && job.data.userId === req.user.id;
}

// Job Status
jobRouter.get('/job-status/:jobId', authPy, async (req, res) => {
  try {
    const job = await predictionQueue.getJob(req.params.jobId);

    if (!job || !ownsJob(job, req)) {
      return res.status(404).json({ status: 'not found' });
    }

    const state = await job.getState();

    res.json({
      jobId: job.id,
      state // waiting, active, completed, failed, delayed
    });

  } catch (err) {
    console.error('Error fetching job status:', err);
    res.status(500).json({ error: 'Error fetching job status' });
  }
});


// Job Result
jobRouter.get('/job-result/:jobId', authPy, async (req, res) => {
  try {
    const job = await predictionQueue.getJob(req.params.jobId);

    if (!job || !ownsJob(job, req)) {
      return res.status(404).json({ error: 'Job not found' });
    }

    const state = await job.getState();

    if (state === 'failed') {
      // job.failedReason is raw Python stderr — stack traces and absolute
      // server paths — and was being rendered verbatim to the patient.
      // Keep the detail server-side.
      console.error(`Job ${job.id} failed:`, job.failedReason);
      return res.json({
        status: 'failed',
        error: 'The prediction could not be completed. Please try again.'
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
    console.error('Error fetching job result:', err);
    res.status(500).json({ error: 'Error fetching job result' });
  }
});

module.exports = jobRouter;