//Import from packages
const express = require('express');
const BodyParser = require('body-parser');
const cors = require('cors');

//Import from files
const authRouter = require('./routes/user.routes');
const testCardioRouter = require('./routes/cardiodata.routes');
const pyRouter = require('./routes/py.routes');
const testDiaRouter = require('./routes/diadata.routes');
const testLungRouter = require('./routes/lungdata.routes');
const otpRouter = require('./routes/otp.routes');
const jobRouter = require('./routes/job.routes');
//Init
const app = express();

// Request logging. There was no logger of any kind before this, so a request
// that 404'd or 500'd left no trace in the terminal at all. Registered as the
// very first middleware so it also catches body-parser rejections that never
// reach a route. Set QUIET_LOGS=1 in server/.env to silence it.
if (process.env.QUIET_LOGS !== '1') {
  app.use((req, res, next) => {
    const startedAt = process.hrtime.bigint();
    res.on('finish', () => {
      const ms = Number(process.hrtime.bigint() - startedAt) / 1e6;
      const status = res.statusCode;
      const colour =
        status >= 500 ? 31 : status >= 400 ? 33 : status >= 300 ? 36 : 32;
      console.log(
        `\x1b[90m${new Date().toISOString().slice(11, 19)}\x1b[0m ` +
          `${req.method.padEnd(6)} ${req.originalUrl} ` +
          `\x1b[${colour}m${status}\x1b[0m ${ms.toFixed(1)}ms`
      );
    });
    next();
  });
}

// middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({extended:true}));
app.use(BodyParser.json());
app.use(authRouter);
app.use(testCardioRouter);
app.use(testDiaRouter);
app.use(testLungRouter);
app.use(pyRouter);
app.use(otpRouter);
app.use('/api',jobRouter);

// 404 — previously an unmatched path fell through to Express's default
// finalhandler, which returns an HTML page.
app.use((req, res) => {
  res.status(404).json({ error: `Cannot ${req.method} ${req.originalUrl}` });
});

// Global error handler. Without this, Express's built-in finalhandler includes
// the full stack trace in the response body whenever NODE_ENV !== 'production'
// — and NODE_ENV is never set anywhere in this project. A malformed JSON body
// was enough to return absolute server paths to the client.
//
// Mongoose validation failures are mapped to 400 rather than 500: they are
// user input errors (a height outside 100-250cm, a swapped blood-pressure
// pair), and returning 500 made the UI report the user's own typo as a server
// fault.
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  if (err && err.name === 'ValidationError') {
    const detail = Object.values(err.errors || {})
      .map((e) => e.message)
      .join('; ');
    return res.status(400).json({ msg: detail || 'Invalid submission' });
  }
  if (err && err.name === 'CastError') {
    return res.status(400).json({ msg: 'Malformed identifier' });
  }
  if (err && err.type === 'entity.parse.failed') {
    return res.status(400).json({ msg: 'Malformed JSON body' });
  }
  console.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

module.exports = app;