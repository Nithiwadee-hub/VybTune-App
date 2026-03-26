import express from "express";
import cors from "cors";
import fetch from "node-fetch";

const app = express();
app.use(cors()); // เปิด CORS ให้เว็บเราเรียกได้

// forward -> https://itunes.apple.com/<path>?<query>
app.get("/itunes/*", async (req, res) => {
  try {
    const target = "https://itunes.apple.com" + req.path.replace("/itunes", "") + (req.url.includes("?") ? req.url.slice(req.url.indexOf("?")) : "");
    const r = await fetch(target, { headers: { "User-Agent": "Mozilla/5.0" } });
    const body = await r.arrayBuffer();

    // ส่งต่อ header สำคัญ + เปิด CORS
    res.set({
      "content-type": r.headers.get("content-type") || "application/json; charset=utf-8",
      "cache-control": "public, max-age=60",
      "access-control-allow-origin": "*"
    });
    res.status(r.status).send(Buffer.from(body));
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: "proxy_failed" });
  }
});

const PORT = process.env.PORT || 8787;
app.listen(PORT, () => console.log("VybTune proxy running on http://localhost:" + PORT));
