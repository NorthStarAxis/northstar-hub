// index.ts: the entry point. It creates the Express app and starts listening.
import express from "express";
import { pool } from "./db.js"; // .js even though the file is .ts: that's how NodeNext works

const app = express();
app.use(express.json()); // lets the API read JSON sent in request bodies

// Health check: open http://localhost:3000/health in the browser.
// If you see { ok: true }, the API AND the database are both working.
app.get("/health", async (_req, res) => {
  try {
    await pool.query("SELECT 1");
    res.json({ ok: true });
  } catch (err) {
    console.error(err);
    res.status(500).json({ ok: false, error: "database not reachable" });
  }
});

// Plans
app.get("/plans", async (_req, res) => {
  try {
    const result = await pool.query("SELECT * FROM plans");
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "could not load plans" });
  }
});

// Clients
app.get("/clients/:id", async (req, res) => {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) {
      return res.status(400).json({ error: "Invalid client id" });
    }

    const result = await pool.query("SELECT * FROM clients WHERE id = $1", [id]);
    if (result.rows.length === 0) {
      return res.status(404).json({ error: "client not found" });
    }
    res.json(result.rows[0]);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "could not load client" });
  }
});

app.get("/clients", async (_req, res) => {
  try {
    const result = await pool.query("SELECT * FROM clients");
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "could not load clients" });
  }
});

const port = Number(process.env.API_PORT) || 3000;
app.listen(port, () => console.log(`API running on http://localhost:${port}`));
