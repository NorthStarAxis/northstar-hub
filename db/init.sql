-- Database schema for Northstar Hub v1.
-- Postgres runs this file automatically the FIRST time the container starts.
-- Read it table by table: each one is a "thing" the app knows about,
-- and REFERENCES lines are the links between them.

-- A business you work for (e.g. Casa Sul Mare).
CREATE TABLE clients (
  id          SERIAL PRIMARY KEY,           -- auto-increasing number: 1, 2, 3...
  name        TEXT NOT NULL,
  email       TEXT NOT NULL,                -- billing/contact email
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- People who can log in. Kept separate from clients because:
-- you (admin) are not a client, and one client might have 2 logins later.
CREATE TABLE users (
  id             SERIAL PRIMARY KEY,
  email          TEXT NOT NULL UNIQUE,      -- UNIQUE: no two accounts with the same email
  password_hash  TEXT NOT NULL,             -- NEVER the real password, only a hash (Step 3)
  role           TEXT NOT NULL CHECK (role IN ('admin', 'client')),
  client_id      INTEGER REFERENCES clients(id) ON DELETE CASCADE, -- NULL for admin
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Your price list: maintenance plans.
CREATE TABLE plans (
  id                   SERIAL PRIMARY KEY,
  name                 TEXT NOT NULL,       -- e.g. 'Base', 'Pro'
  monthly_price_cents  INTEGER NOT NULL     -- money in CENTS (2900 = €29.00), never floats
);

-- A website you built/maintain for a client.
CREATE TABLE sites (
  id         SERIAL PRIMARY KEY,
  client_id  INTEGER NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  domain     TEXT NOT NULL,                 -- e.g. 'casasulmarecatania.it'
  status     TEXT NOT NULL DEFAULT 'live' CHECK (status IN ('in_progress', 'live', 'paused'))
);

-- Which plan a site is on, and when the next payment is due.
CREATE TABLE subscriptions (
  id                 SERIAL PRIMARY KEY,
  site_id            INTEGER NOT NULL REFERENCES sites(id) ON DELETE CASCADE,
  plan_id            INTEGER NOT NULL REFERENCES plans(id),
  start_date         DATE NOT NULL,
  next_payment_date  DATE NOT NULL,
  status             TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'cancelled'))
);

-- Every payment received.
CREATE TABLE payments (
  id               SERIAL PRIMARY KEY,
  subscription_id  INTEGER NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE,
  amount_cents     INTEGER NOT NULL,
  paid_at          DATE NOT NULL,
  method           TEXT,                    -- e.g. 'bonifico', 'paypal'
  note             TEXT
);

-- Fake data so you have something to look at while building.
INSERT INTO plans (name, monthly_price_cents) VALUES ('Base', 2900), ('Pro', 5900);
INSERT INTO clients (name, email) VALUES ('Demo Client', 'demo@example.com');
INSERT INTO sites (client_id, domain) VALUES (1, 'demo-client.it');
INSERT INTO subscriptions (site_id, plan_id, start_date, next_payment_date)
  VALUES (1, 1, '2026-11-01', '2026-12-01');
INSERT INTO payments (subscription_id, amount_cents, paid_at, method)
  VALUES (1, 2900, '2026-11-01', 'bonifico');
