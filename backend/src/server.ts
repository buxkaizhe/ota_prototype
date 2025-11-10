import express, { Request, Response } from "express";
import cors from "cors";
import path from "path";
import { fileURLToPath } from "url";
import fs from "fs";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = 3000;

// Enable CORS for all origins (for development)
app.use(cors());

// Log all requests
app.use((req, _res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.url}`);
  next();
});

// Path to the assets directory
// This will serve the built VueJS app from ../webui/dist
const assetsDir = path.join(__dirname, "../../webui/dist");

// Endpoint to check asset version
app.get("/version.json", (_req: Request, res: Response) => {
  const versionPath = path.join(assetsDir, "version.json");

  if (fs.existsSync(versionPath)) {
    res.sendFile(versionPath);
  } else {
    // Generate version.json if it doesn't exist
    const files: string[] = [];

    const scanDir = (dir: string, baseDir: string = dir) => {
      const items = fs.readdirSync(dir);

      for (const item of items) {
        const fullPath = path.join(dir, item);
        const stat = fs.statSync(fullPath);

        if (stat.isDirectory()) {
          scanDir(fullPath, baseDir);
        } else {
          const relativePath = path.relative(baseDir, fullPath);
          files.push(relativePath);
        }
      }
    };

    if (fs.existsSync(assetsDir)) {
      scanDir(assetsDir);
    }

    const version = {
      version: "1.0.0",
      timestamp: new Date().toISOString(),
      files: files,
    };

    res.json(version);
  }
});

// Serve individual files
app.get("/:file(*)", (req: Request, res: Response) => {
  const filePath = path.join(assetsDir, req.params.file);

  if (fs.existsSync(filePath)) {
    res.sendFile(filePath);
  } else {
    res.status(404).json({ error: "File not found" });
  }
});

app.listen(PORT, () => {
  console.log("═══════════════════════════════════════════════════════");
  console.log("  OTA Update Server");
  console.log("═══════════════════════════════════════════════════════");
  console.log(`  Server running on port ${PORT}`);
  console.log(`  Assets directory: ${assetsDir}`);
  console.log("");
  console.log("  Endpoints:");
  console.log(`    - GET http://localhost:${PORT}/version.json`);
  console.log(`    - GET http://localhost:${PORT}/<filename>`);
  console.log("");
  console.log("  For Android Emulator use: http://10.0.2.2:3000");
  console.log("  For iOS Simulator use: http://localhost:3000");
  console.log("  For Physical Device use: http://<YOUR_IP>:3000");
  console.log("═══════════════════════════════════════════════════════");
});
