const { onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { defineString } = require("firebase-functions/params");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const nodemailer = require("nodemailer");

initializeApp();

const smtpHost = defineString("SMTP_HOST");
const smtpPort = defineString("SMTP_PORT");
const smtpUser = defineString("SMTP_USER");
const smtpPass = defineString("SMTP_PASS");

// Runs in the cloud when a users document changes, even if the app is closed.
exports.onBusinessOwnerApproved = onDocumentUpdated(
  "users/{userId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (!before || !after) {
      return;
    }

    // Customers and admins are ignored. Only a real pending -> active change.
    if (String(after.role || "") !== "business_owner") {
      return;
    }
    const oldStatus = String(before.status || "").trim().toLowerCase();
    const newStatus = String(after.status || "").trim().toLowerCase();
    if (oldStatus !== "pending" || newStatus !== "active") {
      return;
    }

    const email = String(after.email || "").trim();
    if (!email) {
      return;
    }

    // One document per owner. Creating it twice fails, so the email is sent once.
    const userId = event.params.userId;
    const lockRef = getFirestore().collection("approvalEmails").doc(userId);
    try {
      await lockRef.create({
        email: email,
        createdAt: FieldValue.serverTimestamp(),
      });
    } catch (error) {
      return;
    }

    try {
      const port = Number(smtpPort.value());
      const transporter = nodemailer.createTransport({
        host: smtpHost.value(),
        port: port,
        secure: port === 465,
        auth: {
          user: smtpUser.value(),
          pass: smtpPass.value(),
        },
      });
      await transporter.sendMail({
        from: smtpUser.value(),
        to: email,
        subject: "Your HomeBite Business Account Has Been Approved",
        text: "Congratulations! Your HomeBite business account has been approved and is now active. You can now log in and use your business account.",
      });
    } catch (error) {
      await lockRef.delete();
      throw error;
    }
  },
);
