const mongoose = require('mongoose');

const messageSchema = new mongoose.Schema({
  sender: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  content: {
    type: String,
    required: true,
    trim: true
  },
  readAt: {
    type: Date,
    default: null
  }
}, { timestamps: true });

const chatSchema = new mongoose.Schema({
  participants: [{
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  }],
  // For easy querying - store both student and teacher separately
  student: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  teacher: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  messages: [messageSchema],
  lastMessage: {
    content: String,
    sender: mongoose.Schema.Types.ObjectId,
    createdAt: Date
  }
}, { timestamps: true });

// Index for faster queries
chatSchema.index({ student: 1, teacher: 1 }, { unique: true });
chatSchema.index({ participants: 1 });

module.exports = mongoose.model('Chat', chatSchema);
