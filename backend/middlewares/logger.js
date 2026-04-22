const path = require('path');
const fs = require('fs');
const winston = require('winston');
const UAParser = require('ua-parser-js');

// Ensure logs folder exists
const logDir = path.join(__dirname, '../logs');
if (!fs.existsSync(logDir)) fs.mkdirSync(logDir);

// Configure Winston logger
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
    winston.format.json()
  ),
  transports: [
    new winston.transports.File({ 
      filename: path.join(logDir, 'api.log'),
      maxsize: 5 * 1024 * 1024, // 5MB
      maxFiles: 5
    }),
    new winston.transports.Console({ format: winston.format.simple() }) // also print to console
  ]
});

// Middleware to log each API request
const apiLogger = (req, res, next) => {
  const start = Date.now();

  res.on('finish', () => {
    const duration = Date.now() - start;

    // Detect platform
    const uaParser = new UAParser(req.headers['user-agent']);
    const deviceType = uaParser.getDevice().type || 'desktop';
    const osName = uaParser.getOS().name || 'Unknown';
    let platform = 'web';
    if (deviceType === 'mobile' && osName.toLowerCase().includes('android')) platform = 'android';
    else if (deviceType === 'mobile' && osName.toLowerCase().includes('ios')) platform = 'ios';

    const logData = {
      timestamp: new Date().toISOString(),
      method: req.method,
      endpoint: req.originalUrl,
      statusCode: res.statusCode,
      responseType: res.statusCode < 400 ? 'success' : 'failure',
      durationMs: duration,
      platform
    };

    // Print to console
    console.log(logData);

    // Log to file
    logger.info(logData);
  });

  next();
};

module.exports = apiLogger;
