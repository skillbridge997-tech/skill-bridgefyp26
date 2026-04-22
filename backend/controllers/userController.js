// const User = require('../models/User');
// const bcrypt = require('bcryptjs');
// const { STATUS, CATEGORY } = require('../constants/enums');
// const { createdResponse, errorResponse } = require('../utils/response');
// const { SUCCESS, EMAIL_TEMPLATES } = require('../constants/messages');
// const sendEmail = require('../utils/emailService');

// exports.register = async (req, res, next) => {
//   try {
//     const {
//       fullName, email, password, category, board, classes, subjects, mode,
//       address, cityArea, qualification, parentEmail, parentName
//     } = req.body;

//     if (!fullName || !email || !password || !category)
//       return errorResponse(res, 'Missing required fields', 400);

//     if (category === CATEGORY.TEACHER && !qualification)
//       return errorResponse(res, 'Qualification is required for teacher', 400);

//     const existingUser = await User.findOne({ email });
//     if (existingUser) return errorResponse(res, 'User already exists', 409);

//     const hashedPassword = await bcrypt.hash(password, 10);

//     const newUser = new User({
//       fullName, email, password: hashedPassword, category, board, classes, subjects, mode,
//       address, cityArea,
//       qualification: category === CATEGORY.TEACHER ? qualification : undefined,
//       status: STATUS.ACTIVE
//     });

//     await newUser.save();

//     // Parent creation for students
//     if (category === CATEGORY.STUDENT && parentEmail && parentName) {
//       let parentAccount = await User.findOne({ email: parentEmail });
//       let parentPasswordPlain;

//       if (!parentAccount) {
//         parentPasswordPlain = Math.random().toString(36).slice(-8);
//         const hashedParentPassword = await bcrypt.hash(parentPasswordPlain, 10);

//         parentAccount = new User({
//           fullName: parentName,
//           email: parentEmail,
//           password: hashedParentPassword,
//           category: CATEGORY.PARENT,
//           status: STATUS.ACTIVE,
//           parentOf: newUser._id
//         });

//         await parentAccount.save();
//       }

//       newUser.children.push(parentAccount._id);
//       await newUser.save();

//       const emailText = EMAIL_TEMPLATES.PARENT_ACCOUNT_CREATED({
//         parentName,
//         childName: fullName,
//         parentEmail,
//         parentPassword: parentPasswordPlain
//       });

//       await sendEmail(parentEmail, 'Parent Account Created', emailText);
//     }

//     return createdResponse(res, SUCCESS.STUDENT_REGISTERED, {
//       userId: newUser._id,
//       fullName: newUser.fullName,
//       email: newUser.email
//     });

//   } catch (err) {
//     next(err);
//   }
// };
