# ThreatTrace Deployment Guide (Vercel + SQL Server)

## Architecture
- **Frontend & API Routes:** Vercel (`https://threat-trace-delta.vercel.app/`)
- **Cloud Database:** MonsterASP.NET MS SQL Server (or Azure SQL / Somee)
- **Local Viva Backup:** Local SQL Server 2022 (`ThreatTraceDB` on `localhost:1433`)

---

## Step 1: Run Master SQL Script in SSMS
1. Open **SSMS** and connect to your SQL Server (local `localhost` or remote `dbXXXXX.public.databaseasp.net`).
2. Select your target database (`ThreatTraceDB` locally, or your pre-created MonsterASP.NET database).
3. Open [database/ThreatTraceDB_FINAL_MASTER.sql](../database/ThreatTraceDB_FINAL_MASTER.sql) and click **Execute**.

---

## Step 2: Configure Vercel Environment Variables
1. Go to **Vercel Dashboard → Project → Settings → Environment Variables**.
2. Add these variables for **Production** (using your remote SQL Server values, never `localhost`):
   - `DB_SERVER`
   - `DB_PORT` (`1433`)
   - `DB_NAME`
   - `DB_USER`
   - `DB_PASSWORD`
   - `DB_ENCRYPT` (`true`)
   - `DB_TRUST_CERT` (`true`)
   - `AUTH_SECRET` (random secret string)
3. Go to **Deployments → Redeploy**.

---

## Step 3: 5-Step Smoke Test
1. Visit `https://threat-trace-delta.vercel.app/api/health` → confirm `{"ok":true}`.
2. Visit `/register` → create a user (`Admin` or `Analyst`).
3. Visit `/login` → sign in and confirm redirect to `/dashboard` with your name in Header/Sidebar.
4. Add 1 Threat on `/threats` → refresh (`F5`) to confirm persistence.
5. In SSMS, run `SELECT TOP 5 * FROM dbo.Threats ORDER BY ThreatID DESC;` to confirm the row is in SQL Server.
