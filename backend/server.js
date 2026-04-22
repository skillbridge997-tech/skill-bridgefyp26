require('dotenv').config();

// Debug: Check if env vars are loaded early
console.log('🔧 Environment Check:');
console.log('   DISABLE_EMAIL:', process.env.DISABLE_EMAIL);
console.log('   NODE_ENV:', process.env.NODE_ENV);
console.log('   SMTP_HOST:', process.env.SMTP_HOST || 'not set');
console.log('   SMTP_PORT:', process.env.SMTP_PORT || 'not set');

const mongoose = require('mongoose');
const app = require('./app');

const PORT = process.env.PORT || 8080;
const HOST = '0.0.0.0'; // Listen on all network interfaces
const MONGO_URI = 'mongodb://localhost:27017/eLearning';

mongoose.connect(MONGO_URI)
  .then(() => {
    console.log('MongoDB connected');
    app.listen(PORT, HOST, () => {
      console.log(`Server running on port ${PORT}`);
      console.log(`Local: http://10.178.176.91:${PORT}`);
      console.log(`Network: http://10.178.176.91:${PORT}`);
    });
  })
  .catch(err => console.error('MongoDB connection error:', err));


