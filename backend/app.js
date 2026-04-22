const express = require('express');
const app = express();
const apiLogger = require('./middlewares/logger'); 
const errorHandler = require('./middlewares/errorHandler');
const authMiddleware = require('./middlewares/authMiddleware');
const authRoutes = require('./routes/authRoutes');
const teacherRoutes = require('./routes/teacherRoutes');
const studentRoutes = require('./routes/studentRoutes');
const courseRoutes = require('./routes/courseRoutes');
const ratingRoutes = require('./routes/ratingRoutes');
const chatRoutes = require('./routes/chatRoutes');
const parentRoutes = require('./routes/parentRoutes');


require('dotenv').config();

// Increase payload size limit for base64 images (50MB)
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ limit: '50mb', extended: true }));
app.use(apiLogger); 

app.use('/api/auth', authRoutes);

// Protected routes (JWT required)
app.use('/api/teacher', authMiddleware, teacherRoutes);

console.log('Student routes loaded:', typeof studentRoutes);
app.use('/api/student', authMiddleware, studentRoutes);

app.use('/api/courses', courseRoutes);

// Rating routes (protected - students can rate teachers)
app.use('/api/ratings', authMiddleware, ratingRoutes);

// Chat routes (protected - for students and teachers)
app.use('/api/chats', authMiddleware, chatRoutes);

// Parent routes (protected - parents can see children data)
app.use('/api/parent', authMiddleware, parentRoutes);

// Catch-all for debugging 404s
app.use((req, res, next) => {
  console.log(`404 - Route not found: ${req.method} ${req.path}`);
  next();
});

app.use(errorHandler);

module.exports = app;
