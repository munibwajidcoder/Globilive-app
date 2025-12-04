import dotenv from "dotenv";
import admin from "firebase-admin";

dotenv.config();

let firebaseEnabled = process.env.ENABLE_AUTH === "true";

if (firebaseEnabled) {
  admin.initializeApp({
    credential: admin.credential.cert(process.env.FIREBASE_SERVICE_ACCOUNT_PATH),
  });
}

export const config = {
  appId: process.env.APP_ID,
  appCertificate: process.env.APP_CERTIFICATE,
  expireTime: Number(process.env.TOKEN_EXPIRE_SECONDS),
  port: Number(process.env.PORT),
  firebaseEnabled,
  admin,
};
