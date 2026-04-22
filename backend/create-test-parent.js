const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
require('dotenv').config();

// Use the same URI from server.js since it's hardcoded there or in .env
const MONGO_URI = 'mongodb://localhost:27017/eLearning'; 

const User = require('./models/User');

async function createTestParent() {
  try {
    await mongoose.connect(MONGO_URI);
    console.log('Connected to MongoDB');

    const testEmail = 'parent@test.com';
    const testPassword = 'parent123';
    
    // Check if exists
    const existing = await User.findOne({ email: testEmail });
    if (existing) {
      console.log('Test parent already exists. Updating password...');
      existing.password = await bcrypt.hash(testPassword, 10);
      existing.category = 'parent';
      await existing.save();
    } else {
      console.log('Creating new test parent...');
      const hashedPassword = await bcrypt.hash(testPassword, 10);
      const testParent = new User({
        fullName: 'Test Parent',
        email: testEmail,
        password: hashedPassword,
        category: 'parent',
        status: 'active'
      });
      await testParent.save();
    }

    console.log('===========================================');
    console.log('✅ TEST PARENT ACCOUNT READY');
    console.log(`📧 Email/Username: ${testEmail}`);
    console.log(`🔑 Password: ${testPassword}`);
    console.log('===========================================');
    
    process.exit(0);
  } catch (err) {
    console.error('Error creating test parent:', err);
    process.exit(1);
  }
}

createTestParent();
