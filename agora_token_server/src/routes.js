import express from "express";
import { generateToken } from "./token_controller.js";

const router = express.Router();

router.post("/generate", generateToken);

export default router;
