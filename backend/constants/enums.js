const CATEGORY = {
  STUDENT: 'student',
  TEACHER: 'teacher',
  PARENT: 'parent'
};

const STATUS = {
  ACTIVE: 'active',
  BLOCKED: 'blocked',
  SUSPENDED: 'suspended'
};

const BOARD = {
  KARACHI: 'karachi_board',
  CAMBRIDGE: 'cambridge',
  O_LEVEL: 'o_level',
  A_LEVEL: 'a_level'
};

const MODE = {
  ONLINE: 'online',
  OFFLINE: 'offline',
  BOTH: 'both'
};

const CLASS = ['9', '10', '11', '12'];

const SUBJECTS = [
  // Pakistan 9-12
  'Math', 'Physics', 'Chemistry', 'Biology', 'English', 'Urdu', 'Islamiyat', 'Pak Studies', 'Computer Science',
  // O-Level
  'O-Level Math','O-Level Physics','O-Level Chemistry','O-Level Biology','O-Level English','O-Level Urdu',
  'O-Level Computer Science','O-Level Economics','O-Level Accounting','O-Level Business Studies','O-Level Psychology',
  // A-Level
  'A-Level Math','A-Level Physics','A-Level Chemistry','A-Level Biology','A-Level English','A-Level Urdu',
  'A-Level Computer Science','A-Level Economics','A-Level Accounting','A-Level Business Studies','A-Level Psychology',
  'A-Level Sociology','A-Level Global Perspectives'
];

module.exports = { CATEGORY, STATUS, BOARD, MODE, CLASS, SUBJECTS };
