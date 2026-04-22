const mongoose = require('mongoose');

const courseSchema = new mongoose.Schema({
  teacher: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },

  // Basic Course Info
  title: { type: String, required: true },
  description: { type: String },
  subject: { type: String, required: true },
  classLevel: { type: String },  

  // Schedule
  startDate: { type: Date, required: true },
  endDate: { type: Date, required: true },
  classDays: [{ type: String }],
  startTime: { type: String },
  endTime: { type: String },

  // Fees
  hourlyFee: { type: Number },
  totalCreditHours: { type: Number },

  // Demo Video URL (optional YouTube link)
  demoVideoUrl: { 
    type: String, 
    default: null,
    validate: {
      validator: function(v) {
        if (!v) return true; // null/empty is allowed
        // YouTube URL validation regex - supports all YouTube formats with query params
        const youtubeRegex = /^(https?:\/\/)?(www\.)?(youtube\.com\/(watch\?v=|embed\/|v\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})((\?|&).*)?$/;
        return youtubeRegex.test(v);
      },
      message: 'Invalid YouTube URL. Please provide a valid YouTube link.'
    }
  },

  // Auto updated when students enroll
  studentCount: { type: Number, default: 0 }

}, { timestamps: true });

module.exports = mongoose.model("Course", courseSchema);
