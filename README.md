# Northstar Hub

The client area for Northstar Axis. Clients log in and see their plan, their site, their next payment date, and their payment history.

**Stack:** TypeScript · Node.js + Express · PostgreSQL · Docker · React (from Step 5)

---

## How we work

1. **I explain** the concept before each step (what it is, why it exists, how it fits).
2. **You write** the code. I give hints, not finished files.
3. **I review** what you wrote, like a senior dev on a real team.
4. **You explain it back.** If you can't explain a line in one sentence, we're not done. That's exactly what interviewers check.

---

## First run (Step 0)

Requirements: Node.js 22+, Docker Desktop, Git.

```bash
cp .env.example .env          # then change DB_PASSWORD
docker compose up -d          # starts Postgres (runs db/init.sql the first time)
cd api
npm install
npm run dev
```

Open http://localhost:3000/health and you should see `{"ok":true}`.

Useful commands:
- `docker compose ps`: is the database running?
- `docker compose down`: stop it (data is kept).
- `docker compose down -v`: stop it **and delete all data** (init.sql runs again next time).

---

## Roadmap v1

Tick each box only when it works **and** you can explain it.

### Step 1: Understand what's already here
- [ ] Read `docker-compose.yml`, `db/init.sql`, `api/src/db.ts` and `api/src/index.ts` (all commented)
- [ ] Connect to the DB with a GUI (TablePlus, DBeaver or pgAdmin) and look at the tables
- [ ] Write by hand a SQL query that shows each client with their site, plan and next payment date (hint: `JOIN`)

**Learn:** containers vs. images, ports, volumes, primary/foreign keys, why money is stored in cents.

### Step 2: Your first endpoints
- [ ] `GET /plans` returns all plans as JSON
- [ ] `GET /clients/:id` returns one client, or `404` if it doesn't exist
- [ ] Move routes into `src/routes/` files (one file per resource)

**Learn:** REST, HTTP methods and status codes, route params, SQL injection and why you always use `$1` parameters.

### Step 3: Authentication
- [ ] `POST /auth/login`: check the email and password (bcrypt), return a token (JWT)
- [ ] A small script to create your admin user with a hashed password
- [ ] Middleware `requireAuth` that blocks requests without a valid token

**Learn:** hashing vs. encryption, how JWT works, httpOnly cookies vs. localStorage.

### Step 4: Permissions
- [ ] `GET /me/dashboard`: a client sees **only their own** sites, plan, next payment and payments
- [ ] `requireAdmin` middleware; admin CRUD for clients, sites, subscriptions, payments
- [ ] Test it by trying to read another client's data. It must fail.

**Learn:** authentication vs. authorization, the #1 security bug in real apps (IDOR).

### Step 5: React frontend
- [ ] Create `web/` with Vite + React + TypeScript
- [ ] Login page → client dashboard
- [ ] Simple admin pages

**Learn:** components, state, `useEffect`, fetching from your API, CORS.

### Step 6: Tests + CI
- [ ] API tests with Vitest + Supertest (login, permissions)
- [ ] GitHub Actions running the tests on every push

### Step 7: Docker everything + deploy
- [ ] Dockerfile for the API, add it to `docker-compose.yml`
- [ ] Deploy to a VPS on `area.northstaraxis.com` with HTTPS
- [ ] Daily database backup

**v2 (later):** invoice PDFs, email payment reminders, preview approval, OTP contract acceptance.
