const User = require('../models/User');
const Enrollment = require('../models/Enrollment');
const { errorResponse, successResponse } = require('../utils/response');

exports.getParentDashboard = async (req, res, next) => {
  try {
    const parentId = req.user.id;
    
    // Find parent and populate children
    const parent = await User.findById(parentId).populate('children');
    
    if (!parent) {
      return errorResponse(res, 'Parent not found', 404);
    }

    const childrenData = [];
    const childrenList = parent.children || [];

    // For each child, get their enrollments
    for (const child of childrenList) {
      if (!child) continue;
      
      const enrollments = await Enrollment.find({ student: child._id })
        .populate({
          path: 'course',
          populate: {
            path: 'teacher',
            select: 'fullName email phone image'
          }
        });

      childrenData.push({
        childId: child._id,
        fullName: child.fullName,
        email: child.email,
        phone: child.phone,
        image: child.image,
        board: child.board,
        classes: child.classes,
        subjects: child.subjects,
        enrollments: enrollments || []
      });
    }

    return successResponse(res, 'Parent dashboard data fetched', {
      children: childrenData
    });

  } catch (err) {
    console.error('Get Parent Dashboard error:', err);
    next(err);
  }
};
