//Import form packages
const dotenv = require('dotenv');

//Import from files
const app = require('./app');
const connectDB = require('./config/db');

dotenv.config({});

//Init
const port = process.env.PORT || 3000;


app.listen(port, "0.0.0.0", () => {
  connectDB();
  console.log(`Server running at ${port}`);
})

