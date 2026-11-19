const nodemailer = require("nodemailer");

const createTransporter = () => {
  const gmailUser = process.env.GMAIL_USER;
  const gmailAppPassword = process.env.GMAIL_APP_PASSWORD;

  if (!gmailUser || !gmailAppPassword) {
    throw new Error("Gmail SMTP credentials are not configured");
  }

  return nodemailer.createTransport({
    host: "smtp.gmail.com",
    port: 465,
    secure: true,
    auth: {
      user: gmailUser,
      pass: gmailAppPassword,
    },
  });
};

const sendOtpEmail = async ({ to, otp }) => {
  if (!to || !otp) {
    throw new Error("Recipient email and OTP are required");
  }

  const transporter = createTransporter();

  const mailOptions = {
    from: `"DocNoc" <${process.env.GMAIL_USER}>`,
    to,
    subject: "DocNoc - Password Reset OTP",

    text: `
Hello,

We received a request to reset your DocNoc password.

Your OTP is: ${otp}

This OTP expires in 5 minutes.

If you did not request this, please ignore this email.

Regards,
DocNoc Team
    `,

    html: `
      <div style="font-family: Arial, sans-serif; padding: 20px;">
        <h2 style="color: #2563EB;">DocNoc</h2>

        <h3>Password Reset Request</h3>

        <p>We received a request to reset your password.</p>

        <p>Your verification code is:</p>

        <h1 style="
          letter-spacing: 8px;
          color: #2563EB;
        ">${otp}</h1>

        <p>This OTP expires in <strong>5 minutes</strong>.</p>

        <p>If you did not request this, please ignore this email.</p>

        <p>Regards,<br/>DocNoc Team</p>
      </div>
    `,
  };

  return transporter.sendMail(mailOptions);
};

module.exports = {
  sendOtpEmail,
};
