exports.createdResponse = (res, message, data = {}) => {
  return res.status(201).json({ success: true, message, data });
};

exports.errorResponse = (res, message, code = 400) => {
  return res.status(code).json({ success: false, message });
};

exports.successResponse = (res, message, data = {}) => {
  return res.status(200).json({ success: true, message, data });
};
