import { Router } from "express";
import { pool } from "../db.js";   // ../ = go up one folder, to src/


const router = Router();

// Plans
router.get("/", async (_req, res) => {
  try {
    const result = await pool.query("SELECT * FROM plans");
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "could not load plans" });
  }
});

export default router;