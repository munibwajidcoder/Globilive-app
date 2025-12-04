import express from "express";
import cors from "cors";
import { config } from "./config.js";
import routes from "./routes.js";

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
app.use("/api", routes);

// Start server
app.listen(config.port, () => {
  console.log(`Agora Token Server running on port ${config.port}`);
});
