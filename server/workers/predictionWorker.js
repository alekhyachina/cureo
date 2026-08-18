require('dotenv').config();

const mongoose = require('mongoose');
const { Worker } = require('bullmq');
const { exec } = require('child_process');
const path = require('path');
const IORedis = require('ioredis');

const CardioData = require('../models/cardiodata');
const DiaData = require('../models/diadata');
const LungData = require('../models/lungdata');

// The diabetes/lung models are scikit-learn 1.2.2 pickles (RandomForest /
// DecisionTree) — sklearn changed the binary tree-node format in a later
// release, so they can't be unpickled by newer scikit-learn. 1.2.2 has no
// Python 3.12 wheel either, so they run in an isolated venv pinned to the
// matching versions instead of the system interpreter.
// Cardio has the mirror-image conflict: mlp_model_prototype.h5 was saved
// with Keras 3.3.3 (its InputLayer config uses `batch_shape`), which Keras 2
// cannot deserialize — it fails with "Unrecognized keyword arguments:
// ['batch_shape']". So cardio gets its own venv on TensorFlow 2.x/Keras 3.
const LEGACY_PYTHON = path.join(__dirname, '..', 'mlmodels', '.venv-legacy', 'Scripts', 'python.exe');
const CARDIO_PYTHON = path.join(__dirname, '..', 'mlmodels', '.venv-cardio', 'Scripts', 'python.exe');

// DB connection
mongoose.connect(process.env.URI)
  .then(() => console.log("Worker DB connected"))
  .catch(err => console.error("Worker DB connection error:", err));

// Redis connection
const connection = new IORedis({
  host: '127.0.0.1',
  port: 6379,
  maxRetriesPerRequest: null
});

const worker = new Worker(
  'predictionQueue',
  async (job) => {

    if (job.name !== 'prediction') return;

    const { type, dataId } = job.data;

    if (!type || !dataId) {
      throw new Error("Invalid job data");
    }

    console.log(`Processing job ${job.id} | type: ${type} | ID: ${dataId}`);

    let scriptPath;
    let Model;
    let pythonExecutable = 'python';

    switch (type) {
      case 'cardio':
        scriptPath = path.join(
          __dirname,
          '..',
          'mlmodels',
          'cardiovascular',
          'scripts',
          'predict.py'
        );
        Model = CardioData;
        pythonExecutable = CARDIO_PYTHON;
        break;

      case 'diabetes':
        scriptPath = path.join(
          __dirname,
          '..',
          'mlmodels',
          'diabetes',
          'scripts',
          'predict.py'
        );
        Model = DiaData;
        pythonExecutable = LEGACY_PYTHON;
        break;

      case 'lung':
        scriptPath = path.join(
          __dirname,
          '..',
          'mlmodels',
          'lung',
          'scripts',
          'predict.py'
        );
        Model = LungData;
        pythonExecutable = LEGACY_PYTHON;
        break;

      default:
        throw new Error("Invalid prediction type");
    }

    const command = `"${pythonExecutable}" "${scriptPath}" "${dataId}"`;

    const options = {
      env: {
        ...process.env,
        PYTHONIOENCODING: 'utf-8',
        URI: process.env.URI
      },
      timeout: 30000
    };

    // Execute Python
    const stdout = await new Promise((resolve, reject) => {
      exec(command, options, (error, stdout, stderr) => {

        if (error) {
          console.error("Python execution error:", error.message);
          return reject(new Error("Python execution failed"));
        }

        // stderr alone isn't a failure — Python/TensorFlow/sklearn print
        // warnings there on successful runs too. `error` above already
        // covers real failures (non-zero exit code).
        if (stderr) {
          console.warn("Python stderr (non-fatal):", stderr);
        }

        resolve(stdout);
      });
    });

    // Parse JSON
    let result;
    try {
      result = JSON.parse(stdout);
    } catch (err) {
      console.error("Invalid JSON:", stdout);
      throw new Error("Invalid JSON from Python");
    }

    // Validate ML output
    if (!result.predicted_class || !result.predicted_probability) {
      throw new Error("Invalid prediction output");
    }

    // Inputs the model had to extrapolate on. Only the cardio script emits
    // these today; the others simply return an empty list.
    const warnings = Array.isArray(result.warnings) ? result.warnings : [];

    // DB update
    const updated = await Model.findByIdAndUpdate(
      dataId,
      {
        predictionResult: result.predicted_class,
        predictedProbability: result.predicted_probability,
        warnings
      },
      { new: true }
    );

    if (!updated) {
      throw new Error("DB update failed");
    }

    console.log(
      `Prediction stored for ${dataId}` +
        (warnings.length ? ` (${warnings.length} range warning(s))` : '')
    );

    return {
      predictionResult: result.predicted_class,
      predictedProbability: result.predicted_probability,
      warnings
    };
  },
  { connection }
);

// lifecycle logging
worker.on('completed', (job) => {
  console.log(`Job ${job.id} completed`);
});

worker.on('failed', (job, err) => {
  console.error(`Job ${job.id} failed:`, err.message);
});

console.log("Worker running...");