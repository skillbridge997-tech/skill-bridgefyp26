const mongoose = require('mongoose');
const { CATEGORY, BOARD, MODE, CLASS, SUBJECTS, STATUS } = require('../constants/enums');

const userSchema = new mongoose.Schema({
  fullName: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  category: { type: String, enum: Object.values(CATEGORY), required: true },
  board: { type: String, enum: Object.values(BOARD) },
  classes: [{ type: String, enum: CLASS }],
  subjects: [{ type: String, enum: SUBJECTS }],
  mode: { type: String, enum: Object.values(MODE) },
  address: { type: String },
  cityArea: { type: String },
  phone: { type: String },
  status: { type: String, enum: Object.values(STATUS), default: STATUS.ACTIVE },
  image: { type: String },
  qualification: {
    type: String,
    required: function() { return this.category === CATEGORY.TEACHER; }
  },
  parentOf: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  children: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
  
  // ✅ Extra fields only for teachers
  hourlyFee: { type: Number },
  offlineFee: { type: Number },
  onlineFee: { type: Number },
  packageFee: { type: Number },
  creditHours: { type: Number },
  experienceYears: { type: Number },
  about: { type: String },

  // ✅ Average rating (auto-updated)
  avgRating: { type: Number, default: 0 },

  // ✅ OTP verification code (stored after successful registration)
  verificationCode: { type: String }

}, { timestamps: true });

// Hide sensitive fields
userSchema.set('toJSON', {
  transform: (doc, ret) => {
    delete ret.__v;
    delete ret.password;
    return ret;
  }
});

module.exports = mongoose.model('User', userSchema);
