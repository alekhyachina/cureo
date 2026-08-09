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


module.exports = app;