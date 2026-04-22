const nodemailer = require('nodemailer');

// Create transporter ONLY when needed (lazy initialization)
let transporter = null;

const getTransporter = () => {
  if (transporter) return transporter;
  
  // For Gmail - use App Password (not regular password)
  // Go to: Google Account → Security → 2-Step Verification → App Passwords
  if (process.env.EMAIL_SERVICE === 'gmail') {
    transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS // Must be Gmail App Password (16 chars, no spaces)
      }
    });
    console.log('📧 Gmail transporter configured');
  } else if (process.env.SMTP_HOST) {
    transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: Number(process.env.SMTP_PORT) || 587,
      secure: process.env.SMTP_SECURE === 'true',
      auth: {
        user: process.env.SMTP_USER || process.env.EMAIL_USER,
        pass: process.env.SMTP_PASS || process.env.EMAIL_PASS
      }
    });
    console.log('📧 SMTP transporter configured');
  }
  
  return transporter;
};

// Generate 6-digit OTP
const generateOTP = () => {
  return Math.floor(100000 + Math.random() * 900000).toString();
};

const sendEmail = async (to, subject, text, html = null) => {
  // ✅ Check DISABLE_EMAIL FIRST - before doing anything
  if (process.env.DISABLE_EMAIL === 'true') {
    console.log('========================================');
    console.log('📧 EMAIL DISABLED - Skipping email send');
    console.log(`   To: ${to}`);
    console.log(`   Subject: ${subject}`);
    console.log(`   Body: ${text}`);
    console.log('========================================');
    return { success: true, skipped: true };
  }

  try {
    const transport = getTransporter();
    
    if (!transport) {
      console.error('❌ No email transporter configured. Check EMAIL_SERVICE or SMTP_HOST in .env');
      return { success: false, error: 'No email transporter configured' };
    }

    const mailOptions = { 
      from: `"eLearning App" <${process.env.EMAIL_USER}>`, 
      to, 
      subject, 
      text
    };

    // Add HTML if provided
    if (html) {
      mailOptions.html = html;
    }

    const info = await transport.sendMail(mailOptions);
    console.log(`✅ Email sent to ${to}: ${info.messageId}`);
    return { success: true, messageId: info.messageId };
  } catch (err) {
    console.error('❌ Error sending email:', err.message || err);
    return { success: false, error: err.message };
  }
};

// Send OTP email with nice formatting
const sendOTPEmail = async (to, otp, fullName) => {
  const subject = 'Verify Your Email - eLearning App';
  
  const text = `Hello ${fullName},\n\nYour OTP verification code is: ${otp}\n\nThis code will expire in 10 minutes.\n\nIf you did not request this, please ignore this email.\n\nThanks,\neLearning Team`;
  
  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
      <h2 style="color: #333;">Email Verification</h2>
      <p>Hello <strong>${fullName}</strong>,</p>
      <p>Your OTP verification code is:</p>
      <div style="background: #f4f4f4; padding: 20px; text-align: center; margin: 20px 0;">
        <h1 style="color: #4CAF50; letter-spacing: 10px; margin: 0;">${otp}</h1>
      </div>
      <p style="color: #666;">This code will expire in <strong>10 minutes</strong>.</p>
      <p style="color: #999; font-size: 12px;">If you did not request this, please ignore this email.</p>
      <hr style="border: none; border-top: 1px solid #eee; margin: 20px 0;">
      <p style="color: #999; font-size: 12px;">eLearning Team</p>
    </div>
  `;

  return await sendEmail(to, subject, text, html);
};

// Send Parent Welcome email
const sendParentWelcomeEmail = async (to, parentName, childName, password) => {
  const subject = 'Parent Account Created - eLearning App';
  
  const text = `Hello ${parentName},\n\nYour child ${childName} has successfully registered on our platform.\n\nYour parent account has been created.\nUsername: ${to}\nTemporary Password: ${password}\n\nPlease login and manage your child's account.\n\nThanks,\neLearning Team`;
  
  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #eee; padding: 20px; border-radius: 10px;">
      <h2 style="color: #007BFF;">Parent Account Created</h2>
      <p>Hello <strong>${parentName}</strong>,</p>
      <p>Your child <strong>${childName}</strong> has successfully registered on our platform.</p>
      <div style="background: #f8f9fa; padding: 15px; border-radius: 5px; margin: 20px 0;">
        <p style="margin: 5px 0;"><strong>Username:</strong> ${to}</p>
        <p style="margin: 5px 0;"><strong>Temporary Password:</strong> <span style="color: #DC3545; font-weight: bold;">${password}</span></p>
      </div>
      <p>Please login to your dashboard to manage your child's learning journey.</p>
      <hr style="border: none; border-top: 1px solid #eee; margin: 20px 0;">
      <p style="color: #999; font-size: 12px;">eLearning Team</p>
    </div>
  `;

  return await sendEmail(to.trim(), subject, text, html);
};

module.exports = { sendEmail, sendOTPEmail, sendParentWelcomeEmail, generateOTP };