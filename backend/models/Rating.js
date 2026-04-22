const mongoose = require('mongoose');
const { Schema } = mongoose;

const ratingSchema = new Schema({
  teacher: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  student: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  rating: { type: Number, required: true, min: 1, max: 5 },
  comment: { type: String, trim: true }
}, { timestamps: true });

module.exports = mongoose.model('Rating', ratingSchema);
