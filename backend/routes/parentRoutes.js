const express = require('express');
const router = express.Router();
const parentController = require('../controllers/parentController');

// ✅ Get parent dashboard data (children + enrollments)
router.get('/dashboard', parentController.getParentDashboard);

module.exports = router;
