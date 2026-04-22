const Chat = require('../models/Chat');
const Course = require('../models/Course');
const Enrollment = require('../models/Enrollment');
const User = require('../models/User');
const { successResponse, errorResponse } = require('../utils/response');

// Get all chats for a user (shows teachers for students, students for teachers)
exports.getChats = async (req, res) => {
  try {
    const userId = req.user._id;
    const userCategory = req.user.category;

    let chats;

    if (userCategory === 'student') {
      // For students: Get all teachers they're enrolled with
      // First, find all enrollments for this student
      const enrollments = await Enrollment.find({ student: userId })
        .populate({
          path: 'course',
          select: 'teacher title'
        });

      // Get unique teacher IDs
      const teacherIds = [...new Set(enrollments.map(e => e.course?.teacher?.toString()).filter(Boolean))];

      // Get or create chats with each teacher
      const chatPromises = teacherIds.map(async (teacherId) => {
        let chat = await Chat.findOne({ student: userId, teacher: teacherId })
          .populate('teacher', 'fullName image email phone')
          .populate('student', 'fullName image email phone');

        if (!chat) {
          // Create empty chat placeholder (no messages yet)
          chat = await Chat.create({
            student: userId,
            teacher: teacherId,
            participants: [userId, teacherId],
            messages: []
          });
          chat = await Chat.findById(chat._id)
            .populate('teacher', 'fullName image email phone')
            .populate('student', 'fullName image email phone');
        }

        // Count unread messages
        const unreadCount = chat.messages.filter(
          m => m.sender.toString() !== userId.toString() && !m.readAt
        ).length;

        return {
          chatId: chat._id,
          user: chat.teacher, // The other person in the chat
          lastMessage: chat.lastMessage,
          unreadCount,
          updatedAt: chat.updatedAt
        };
      });

      chats = await Promise.all(chatPromises);

    } else if (userCategory === 'teacher') {
      // For teachers: Get all students enrolled in their courses
      const courses = await Course.find({ teacher: userId }).select('_id');
      const courseIds = courses.map(c => c._id);

      const enrollments = await Enrollment.find({ course: { $in: courseIds } })
        .populate('student', '_id');

      // Get unique student IDs
      const studentIds = [...new Set(enrollments.map(e => e.student?._id?.toString()).filter(Boolean))];

      // Get or create chats with each student
      const chatPromises = studentIds.map(async (studentId) => {
        let chat = await Chat.findOne({ student: studentId, teacher: userId })
          .populate('teacher', 'fullName image email phone')
          .populate('student', 'fullName image email phone');

        if (!chat) {
          chat = await Chat.create({
            student: studentId,
            teacher: userId,
            participants: [studentId, userId],
            messages: []
          });
          chat = await Chat.findById(chat._id)
            .populate('teacher', 'fullName image email phone')
            .populate('student', 'fullName image email phone');
        }

        const unreadCount = chat.messages.filter(
          m => m.sender.toString() !== userId.toString() && !m.readAt
        ).length;

        return {
          chatId: chat._id,
          user: chat.student, // The other person in the chat
          lastMessage: chat.lastMessage,
          unreadCount,
          updatedAt: chat.updatedAt
        };
      });

      chats = await Promise.all(chatPromises);
    } else {
      return errorResponse(res, 'Invalid user category for chat', 400);
    }

    // Sort by last activity
    chats.sort((a, b) => new Date(b.updatedAt) - new Date(a.updatedAt));

    return successResponse(res, 'Chats fetched successfully', chats);

  } catch (error) {
    console.error('Get chats error:', error);
    return errorResponse(res, 'Failed to fetch chats', 500);
  }
};

// Get messages for a specific chat
exports.getChatMessages = async (req, res) => {
  try {
    const userId = req.user._id;
    const { chatId } = req.params;
    const { page = 1, limit = 50 } = req.query;

    const chat = await Chat.findById(chatId)
      .populate('teacher', 'fullName image')
      .populate('student', 'fullName image')
      .populate('messages.sender', 'fullName image');

    if (!chat) {
      return errorResponse(res, 'Chat not found', 404);
    }

    // Check if user is a participant
    if (!chat.participants.some(p => p.toString() === userId.toString())) {
      return errorResponse(res, 'You are not a participant of this chat', 403);
    }

    // Mark messages as read
    let hasUnread = false;
    chat.messages.forEach(msg => {
      if (msg.sender._id.toString() !== userId.toString() && !msg.readAt) {
        msg.readAt = new Date();
        hasUnread = true;
      }
    });

    if (hasUnread) {
      await chat.save();
    }

    // Paginate messages (get latest first)
    const startIndex = (page - 1) * limit;
    const messages = chat.messages
      .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
      .slice(startIndex, startIndex + parseInt(limit))
      .reverse(); // Reverse to show oldest first in the slice

    const otherUser = chat.student._id.toString() === userId.toString() 
      ? chat.teacher 
      : chat.student;

    return successResponse(res, 'Messages fetched successfully', {
      chatId: chat._id,
      otherUser,
      messages,
      totalMessages: chat.messages.length,
      currentPage: parseInt(page),
      hasMore: startIndex + parseInt(limit) < chat.messages.length
    });

  } catch (error) {
    console.error('Get chat messages error:', error);
    return errorResponse(res, 'Failed to fetch messages', 500);
  }
};

// Send a message
exports.sendMessage = async (req, res) => {
  try {
    const userId = req.user._id;
    const { chatId } = req.params;
    const { content } = req.body;

    if (!content || !content.trim()) {
      return errorResponse(res, 'Message content is required', 400);
    }

    const chat = await Chat.findById(chatId);

    if (!chat) {
      return errorResponse(res, 'Chat not found', 404);
    }

    // Check if user is a participant
    if (!chat.participants.some(p => p.toString() === userId.toString())) {
      return errorResponse(res, 'You are not a participant of this chat', 403);
    }

    // Add message
    const newMessage = {
      sender: userId,
      content: content.trim(),
      readAt: null
    };

    chat.messages.push(newMessage);

    // Update last message
    chat.lastMessage = {
      content: content.trim().substring(0, 100), // Truncate for preview
      sender: userId,
      createdAt: new Date()
    };

    await chat.save();

    // Get the saved message with sender info
    const savedMessage = chat.messages[chat.messages.length - 1];
    const sender = await User.findById(userId).select('fullName image');

    return successResponse(res, 'Message sent successfully', {
      _id: savedMessage._id,
      sender: {
        _id: sender._id,
        fullName: sender.fullName,
        image: sender.image
      },
      content: savedMessage.content,
      createdAt: savedMessage.createdAt,
      readAt: savedMessage.readAt
    });

  } catch (error) {
    console.error('Send message error:', error);
    return errorResponse(res, 'Failed to send message', 500);
  }
};

// Start a chat with a teacher (for student)
exports.startChat = async (req, res) => {
  try {
    const studentId = req.user._id;
    const { teacherId } = req.body;

    if (req.user.category !== 'student') {
      return errorResponse(res, 'Only students can start a chat with a teacher', 400);
    }

    // Check if student is enrolled with this teacher
    const teacherCourses = await Course.find({ teacher: teacherId }).select('_id');
    const courseIds = teacherCourses.map(c => c._id);

    const enrollment = await Enrollment.findOne({
      student: studentId,
      course: { $in: courseIds }
    });

    if (!enrollment) {
      return errorResponse(res, 'You must be enrolled in a course with this teacher to chat', 403);
    }

    // Check if chat already exists
    let chat = await Chat.findOne({ student: studentId, teacher: teacherId })
      .populate('teacher', 'fullName image email phone');

    if (!chat) {
      chat = await Chat.create({
        student: studentId,
        teacher: teacherId,
        participants: [studentId, teacherId],
        messages: []
      });
      chat = await Chat.findById(chat._id)
        .populate('teacher', 'fullName image email phone');
    }

    return successResponse(res, 'Chat started successfully', {
      chatId: chat._id,
      teacher: chat.teacher
    });

  } catch (error) {
    console.error('Start chat error:', error);
    return errorResponse(res, 'Failed to start chat', 500);
  }
};

// Get unread message count
exports.getUnreadCount = async (req, res) => {
  try {
    const userId = req.user._id;

    const chats = await Chat.find({ participants: userId });

    let totalUnread = 0;
    chats.forEach(chat => {
      totalUnread += chat.messages.filter(
        m => m.sender.toString() !== userId.toString() && !m.readAt
      ).length;
    });

    return successResponse(res, 'Unread count fetched', { unreadCount: totalUnread });

  } catch (error) {
    console.error('Get unread count error:', error);
    return errorResponse(res, 'Failed to fetch unread count', 500);
  }
};
