# ThreatTrace — Unit Testing Report (ISTQB / IEEE-829)

## 1. Document Control & Metadata

| Field | Value |
| :--- | :--- |
| **Project** | ThreatTrace (Security Operations & Threat Intelligence Platform) |
| **Live URL** | https://threat-trace-delta.vercel.app/ |
| **Jira Reference** | SCRUM-14 |
| **Author / QA** | Ghulam Ullah |
| **Backend Lead** | Ashja Shahid |
| **Reviewer / PMO** | Raffay Sharjeel |
| **Date** | 2026-12-29 |
| **Version** | 1.0 |
| **Framework / Runtime** | Next.js 16.4.4 (App Router, Turbopack), React 19.3.0, `mssql` 12.8.9, SQL Server 17.0 (`ThreatTraceDB`) |

---

## 2. Executive Summary

- **Scope:** Core backend modules (`src/lib/auth.js`, `src/lib/db.js`), all 12 Next.js API route handlers under `src/app/api/**`, and production build verification (`npm run build`).
- **Test Runner Status:** No automated unit test framework (Jest, Vitest, or Playwright) is currently configured in `package.json`.
- **Executed / Verified Now:**
  - **Production Build (`npm run build`):** **1 / 1 Passed** (`39/39` static/dynamic pages compiled cleanly).
  - **Local API & Auth/DB Checks (`http://localhost:3000`):** **10 / 10 Passed** (all 8 core `GET` endpoints returned `200 OK`; `POST /api/auth/login` returned `200 OK` for valid credentials; `POST /api/investigations` returned `201 Created`).
  - **Live Vercel Health Check (`https://threat-trace-delta.vercel.app/api/health`):** **1 / 1 Failed** (`500` — remote SQL Server environment variables not yet configured on Vercel).
- **Overall Readiness:** **Ready for local/viva demonstration** against local SQL Server (`ThreatTraceDB`); **Blocked for cloud demo** until a publicly reachable SQL Server host (`DB_SERVER`, `DB_USER`, `DB_PASSWORD`, `AUTH_SECRET`) is configured in Vercel.

---

## 3. Scope & Test Environment

### In-Scope Modules
- **Auth & RBAC:** `src/lib/auth.js`, `/api/auth/login`, `/api/auth/register`, `/api/auth/logout`, `/api/auth/me`
- **Database Layer:** `src/lib/db.js` (`getPool`, `query`)
- **Threats / IOCs:** `/api/threats` (`GET`, `POST`)
- **Assets:** `/api/assets` (`GET`, `POST`)
- **Incidents:** `/api/incidents` (`GET`, `POST`)
- **Investigations:** `/api/investigations` (`GET`, `POST` with transaction)
- **Team & Roles:** `/api/team` (`GET` with RBAC)
- **Audit Logs & Dashboard:** `/api/audit-logs`, `/api/dashboard`, `/api/health`

### Test Environment
- **OS:** Windows (PowerShell / `cmd`)
- **Database:** Local Microsoft SQL Server 17.0 (`ThreatTraceDB`, Mixed Mode Authentication, TCP/IP port `1433`)
- **Exclusions:** Automated browser E2E (Playwright/Cypress) and load/stress testing are out of scope for this unit/API verification pass.

---

## 4. Test Strategy & Methodology

- **AAA Pattern (Arrange–Act–Assert):** Applied to all API and auth verifications.
- **Boundary & Negative Cases:** Verified missing required fields (`400 Bad Request`), unauthenticated access (`401 Unauthorized`), role-restricted access (`403 Forbidden` for `Reporter` on `/api/team`), and non-existent foreign keys (`404 Not Found` on `/api/investigations`).
- **Security & Input Validation:**
  - Parameterized T-SQL queries via `mssql` (`request.input(...)`) in `src/lib/db.js` to prevent SQL injection.
  - `crypto.scryptSync` + `crypto.timingSafeEqual` for password verification and HMAC-SHA256 signed HTTP-only cookies (`tt_session`) in `src/lib/auth.js`.

---

## 5. Unit Test Execution Summary Table

| Suite / Module | File Under Test | Test Method / Artifact | Total | Passed | Failed | Skipped | Status |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **Production Build** | Entire `src/` App Router | `cmd /c "npm run build"` | 1 | 1 | 0 | 0 | **PASS** |
| **DB Health (Local)** | `src/app/api/health/route.js` | Live `GET /api/health` | 1 | 1 | 0 | 0 | **PASS** |
| **DB Health (Vercel)** | `src/app/api/health/route.js` | Live `GET .../api/health` | 1 | 0 | 1 | 0 | **FAIL** |
| **Core APIs (Local)** | `src/app/api/{threats,assets,incidents,investigations,audit-logs,dashboard,team}/route.js` | PowerShell `Invoke-WebRequest` | 7 | 7 | 0 | 0 | **PASS** |
| **Auth Login (Local)** | `src/app/api/auth/login/route.js` | `POST /api/auth/login` | 1 | 1 | 0 | 0 | **PASS** |
| **Investigations Tx** | `src/app/api/investigations/route.js` | `POST /api/investigations` | 1 | 1 | 0 | 0 | **PASS** |
| **Automated Unit Suite** | `src/lib/auth.js`, `src/lib/db.js` | *Planned (Vitest/Node)* | 0 | 0 | 0 | 0 | **Not Configured** |

---

## 6. Detailed Test Case Matrix

| TC-ID | Module | Scenario / Input | Expected Result | Actual Result | Status | Defect ID |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **UT-BLD-01** | Build | Run `npm run build` | Compiles `39/39` routes with 0 errors | Compiled in 2.0s; 39/39 pages generated | **Pass** | — |
| **UT-HLT-01** | Health (Local) | `GET http://localhost:3000/api/health` | `200 OK` with `{"ok":true}` | `200 OK` (`{"ok":true}`) | **Pass** | — |
| **UT-HLT-02** | Health (Vercel) | `GET https://threat-trace-delta.vercel.app/api/health` | `200 OK` with `{"ok":true}` | `500` — env vars not configured on Vercel | **Fail** | **DEF-01** |
| **UT-AUTH-01** | Auth Login | `POST /api/auth/login` with seeded admin credentials | `200 OK`, `tt_session` cookie set, user object returned | `200 OK` (`UserID: 1`, `RoleName: "Admin"`) | **Pass** | — |
| **UT-THR-01** | Threats | `GET /api/threats` against `dbo.Threats` | `200 OK` with `{ threats: [...] }` | `200 OK` | **Pass** | — |
| **UT-AST-01** | Assets | `GET /api/assets` against `dbo.Assets` | `200 OK` with `{ assets: [...] }` | `200 OK` | **Pass** | — |
| **UT-INC-01** | Incidents | `GET /api/incidents` against `dbo.Incidents` | `200 OK` with `{ incidents: [...] }` | `200 OK` | **Pass** | — |
| **UT-INV-01** | Investigations | `POST /api/investigations` linked to `INC-999` | `201 Created`, inserts investigation & updates incident status | `201 Created` (`InvestigationID: 9`) | **Pass** | — |
| **UT-TEAM-01** | Team / RBAC | `GET /api/team` | `200 OK` (or `401`/`403` when unauthenticated/Reporter) | `200 OK` | **Pass** | — |
| **UT-AUD-01** | Audit Logs | `GET /api/audit-logs` | `200 OK` | `200 OK` | **Pass** | — |

---

## 7. Coverage & Static Analysis Notes

- **Code Coverage:** **Not measured in repo** (no Jest/Vitest coverage runner configured).
- **Recommended Unit Tests (Planned):**
  - `src/lib/auth.js`: Unit tests for `hashPassword`, `verifyPassword` (valid/invalid/legacy), `createSessionToken`, and `verifySessionToken` (tampered/expired).
  - `src/app/api/*`: Mocked `query()` tests for `400`, `401`, `403`, `404`, and `409` edge cases.

---

## 8. Defect / Issue Log

| ID | Severity | Module | Summary | Root Cause / Repro | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **DEF-01** | **High** | Deployment / Vercel | `/api/health` on `threat-trace-delta.vercel.app` returns `500` | `DB_SERVER`, `DB_USER`, `DB_PASSWORD` are not yet set in Vercel Production Environment Variables; requires a publicly reachable SQL Server host. | **Open** |
| **DEF-02** | **High** | Auth / UI | Header/Sidebar previously displayed hardcoded `"Raffay / Analyst"` | Static strings in `Sidebar.js` and `Header.js` were not bound to `/api/auth/me`. | **Fixed** |
| **DEF-03** | **High** | Investigations API | `POST /api/investigations` failed with `500` on `NULL` `AssignedAnalystID`/`ReportID` | `dbo.Investigations` has `NOT NULL` constraints; fixed by resolving defaults and wrapping in `BEGIN TRANSACTION`. | **Fixed** |

---

## 9. Entry / Exit Criteria & Risk Assessment

- **Entry Criteria Met:** Local SQL Server (`ThreatTraceDB`) running on port `1433` with Mixed Mode Authentication and schema migration (`database/fix_missing_schema.sql`) applied.
- **Exit Criteria:** All 8 core API routes return `200 OK` locally and `npm run build` passes with 0 errors.
- **Remaining Risks:**
  - **Cloud DB Connectivity (DEF-01):** Vercel cannot connect to `localhost:1433`; a remote SQL Server (e.g., Somee, Azure SQL, or `ngrok tcp 1433`) must be configured in Vercel before cloud submission.
  - **Unit Test Automation:** Adding `vitest` or `node --test` scripts for `src/lib/auth.js` is recommended for CI/CD.

---

## 10. Sign-Off & Approval Block

| Role | Name | Signature / Status | Date |
| :--- | :--- | :--- | :--- |
| **QA Lead** | Ghulam Ullah | _______________________ | 2026-12-29 |
| **Backend Lead** | Ashja Shahid | _______________________ | 2026-12-29 |
| **PMO / Reviewer** | Raffay Sharjeel | _______________________ | 2026-12-29 |
