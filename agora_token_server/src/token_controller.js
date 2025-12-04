import pkg from "agora-access-token";
const { RtcTokenBuilder, RtcRole } = pkg;
import { config } from "./config.js";

export const generateToken = async (req, res) => {
  try {
    const { channelName, uid, authToken } = req.body;

    if (!channelName || !uid) {
      return res.status(400).json({ error: "channelName and uid required" });
    }

    if (config.firebaseEnabled) {
      try {
        await config.admin.auth().verifyIdToken(authToken);
      } catch (e) {
        return res.status(401).json({ error: "Unauthorized user" });
      }
    }

    const role = RtcRole.PUBLISHER;
    const expiration = Math.floor(Date.now() / 1000) + config.expireTime;

    const token = RtcTokenBuilder.buildTokenWithUid(
      config.appId,
      config.appCertificate,
      channelName,
      uid,
      role,
      expiration
    );

    return res.json({
      token,
      expireAt: expiration,
    });

  } catch (error) {
    console.error("Token generation error:", error);
    return res.status(500).json({ error: "Internal Server Error" });
  }
};
