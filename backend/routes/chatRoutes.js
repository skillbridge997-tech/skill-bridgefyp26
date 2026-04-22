const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chatController');

// Get all chats for the logged-in user (teachers for students, students for teachers)
router.get('/', chatController.getChats);

// Get unread message count
router.get('/unread-count', chatController.getUnreadCount);

// Get messages for a specific chat
router.get('/:chatId/messages', chatController.getChatMessages);

// Send a message in a chat
router.post('/:chatId/messages', chatController.sendMessage);

module.exports = router;
