const ERROR = {
  SERVER: 'Something went wrong on the server',
  VALIDATION: 'Validation failed',
  USER_EXISTS: 'User already exists with this email',
  INVALID_CREDENTIALS: 'Invalid email or password',
  INVALID_OTP: 'Invalid or expired OTP',
  OTP_NOT_FOUND: 'OTP not found. Please register again',
  STATUS: (status) => {
    const map = {
      blocked: 'Your account is blocked',
      suspended: 'Your account is suspended'
    };
    return map[status] || 'Unknown status';
  }
};

const SUCCESS = {
  STUDENT_REGISTERED: 'Student registered successfully',
  TEACHER_REGISTERED: 'Teacher registered successfully',
  PARENT_REGISTERED: 'Parent registered successfully',
  LOGIN_SUCCESS: 'Login successful',
  OTP_SENT: 'OTP sent successfully to your email',
  OTP_VERIFIED: 'OTP verified successfully. Registration completed'
};

// Email templates
const EMAIL_TEMPLATES = {
  PARENT_ACCOUNT_CREATED: ({ parentName, childName, parentEmail, parentPassword }) => `
Hello ${parentName},

Your child ${childName} has successfully registered on our platform.

Your parent account has been created.
Email: ${parentEmail}
Password: ${parentPassword || 'Already set'}

Please login and manage your child’s account.

Thanks,
Your Platform Team`,
  OTP_VERIFICATION: ({ fullName, otp }) => `
Hello ${fullName},

Thank you for registering with us!

Your OTP verification code is: ${otp}

This code will expire in 10 minutes.

If you did not request this, please ignore this email.

Thanks,
Your Platform Team`
};

module.exports = { ERROR, SUCCESS, EMAIL_TEMPLATES };
