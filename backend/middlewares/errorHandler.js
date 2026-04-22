const path = require('path');
const fs = require('fs');
const winston = require('winston');
const UAParser = require('ua-parser-js');
const { ERROR } = require('../constants/messages');

const logDir = path.join(__dirname, '../logs');
if (!fs.existsSync(logDir)) fs.mkdirSync(logDir);

const logger = winston.createLogger({
  level: 'error',
  format: winston.format.combine(
    winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
    winston.format.json()
  ),
  transports: [
    new winston.transports.File({ filename: path.join(logDir, 'errors.log'), maxsize: 5 * 1024 * 1024 })
  ]
});

const errorHandler = (err, req, res, next) => {
  const statusCode = err.statusCode || 500;
  const responseType = 'failure';
  const timestamp = new Date().toISOString();
  const endpoint = req.originalUrl;
  const method = req.method;

  const uaParser = new UAParser(req.headers['user-agent']);
  const deviceType = uaParser.getDevice().type || 'desktop';
  const osName = uaParser.getOS().name || 'Unknown';

  let platform = 'web';
  if (deviceType === 'mobile' && osName.toLowerCase().includes('android')) platform = 'android';
  else if (deviceType === 'mobile' && osName.toLowerCase().includes('ios')) platform = 'ios';

  logger.error({
    timestamp,
    method,
    endpoint,
    platform,
    statusCode,
    responseType,
    message: err.message,
    stack: err.stack
  });

  res.status(statusCode).json({ success: false, message: err.message || ERROR.SERVER });
};

module.exports = errorHandler;
