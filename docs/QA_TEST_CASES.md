# ThreatTrace QA Test Case Suite

**Database:** Microsoft SQL Server (`ThreatTraceDB`)  
**Application:** ThreatTrace (Next.js 16 App Router)  
**Purpose:** End-to-end functional, API, RBAC, and SQL Server persistence verification.

---

## 1. Authentication & RBAC

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-AUTH-01** | Auth / Login | High | App running; user exists in `dbo.Users` with `IsActive = 1`. | 1. Navigate to `/login`.<br>2. Enter valid email & password.<br>3. Submit form. | **UI:** Redirects to `/dashboard` with user session active.<br>**API:** Returns `200 OK`.<br>**DB:** `dbo.Users.LastLoginAt` updated (if tracked). | | Not Run |
| **TC-AUTH-02** | Auth / Login (Invalid) | High | App running on `/login`. | 1. Enter wrong password.<br>2. Submit form. | **UI:** Displays invalid credentials error.<br>**API:** Returns `401 Unauthorized`.<br>**DB:** No session created. | | Not Run |
| **TC-AUTH-03** | Auth / Register | Medium | App running on `/register`. | 1. Fill Full Name, Email, Password, Role.<br>2. Submit form. | **UI:** Account created & redirects to `/login` or `/dashboard`.<br>**API:** Returns `201 Created`.<br>**DB:** New row in `dbo.Users` with valid `RoleID`. | | Not Run |
| **TC-AUTH-04** | RBAC / Role Access | High | Logged in as `Reporter` (non-Admin). | 1. Attempt to access `/team` or Admin-only action.<br>2. Attempt restricted API call. | **UI:** Access denied or restricted controls hidden.<br>**API:** Returns `403 Forbidden`.<br>**DB:** No unauthorized write occurs. | | Not Run |

---

## 2. Dashboard Metrics & Filters

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-DASH-01** | Dashboard / Metrics | High | `ThreatTraceDB` has rows in `dbo.Threats`, `dbo.Incidents`, `dbo.Assets`. | 1. Navigate to `/dashboard`.<br>2. Observe stat cards and charts. | **UI:** Stat cards & charts render live counts.<br>**API:** `GET /api/dashboard` returns `200 OK`.<br>**DB:** Counts match `SELECT COUNT(*)` in SSMS. | | Not Run |
| **TC-DASH-02** | Dashboard / Empty DB | Medium | Target tables are empty. | 1. Navigate to `/dashboard`. | **UI:** Shows `0` counts gracefully without crash.<br>**API:** `GET /api/dashboard` returns `200 OK`.<br>**DB:** No SQL errors. | | Not Run |

---

## 3. Threats / Indicators (IoCs)

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-THR-01** | Threats / Create | High | Logged in; on `/threats`. | 1. Click **+ Add Indicator**.<br>2. Enter Type (`IP Address`), Value (`198.51.100.42`), Severity (`High`), Source.<br>3. Submit. | **UI:** Modal closes; new row appears in table.<br>**API:** `POST /api/threats` returns `201 Created`.<br>**DB:** `SELECT TOP 5 * FROM dbo.Threats ORDER BY ThreatID DESC` shows new row. | | Not Run |
| **TC-THR-02** | Threats / Validation | Medium | On `/threats` modal open. | 1. Leave Indicator Value blank.<br>2. Submit. | **UI:** Form prevents submit or shows validation error.<br>**API:** `POST /api/threats` with empty `threatName` returns `400 Bad Request`.<br>**DB:** No row inserted. | | Not Run |
| **TC-THR-03** | Threats / Persistence | High | `TC-THR-01` completed. | 1. Reload `/threats` (`F5`). | **UI:** Newly added threat remains visible.<br>**API:** `GET /api/threats` returns `200 OK` with persisted row.<br>**DB:** Row present in `dbo.Threats`. | | Not Run |
| **TC-THR-04** | Threats / Search & Filter | Low | Multiple threats exist. | 1. Type IP/keyword in search.<br>2. Select Severity filter. | **UI:** Table filters accurately.<br>**API:** `GET /api/threats` returns `200 OK`.<br>**DB:** Matches `dbo.Threats` records. | | Not Run |

---

## 4. Incidents & Linking

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-INC-01** | Incidents / Create | High | On `/incidents`. | 1. Click **+ Report Incident**.<br>2. Fill Title, Category, Severity, Description.<br>3. Submit. | **UI:** Incident appears in list.<br>**API:** `POST /api/incidents` returns `201 Created`.<br>**DB:** `SELECT TOP 5 * FROM dbo.Incidents ORDER BY IncidentID DESC` shows new row. | | Not Run |
| **TC-INC-02** | Incidents / Duplicate Code | Medium | `INC-999` already exists. | 1. `POST /api/incidents` with `incidentCode: "INC-999"`. | **UI:** Visible error banner shown.<br>**API:** Returns `409` or `500` JSON error (never silent).<br>**DB:** Duplicate rejected by `UNIQUE` constraint. | | Not Run |
| **TC-INC-03** | Incidents / Link Assets & IoCs | Medium | Incident, Asset, and Indicator exist. | 1. Link Asset & Indicator to Incident.<br>2. Open `/incidents/[id]`. | **UI:** Linked Asset & Indicator display on detail page.<br>**API:** Returns `200`/`201`.<br>**DB:** Rows exist in `dbo.IncidentAssets` and `dbo.IncidentIndicators`. | | Not Run |
| **TC-INC-04** | Incidents / Reload Persistence | High | `TC-INC-01` completed. | 1. Reload `/incidents`. | **UI:** Created incident persists.<br>**API:** `GET /api/incidents` returns `200 OK`.<br>**DB:** Row present in `dbo.Incidents`. | | Not Run |

---

## 5. Investigations & Updates

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-INV-01** | Investigations / Create & Incident Sync | High | Incident `INC-999` exists in `dbo.Incidents`. | 1. On `/investigations`, click **+ Create Investigation**.<br>2. Enter Title, Related Incident `INC-999`, Status `Open`, Summary.<br>3. Submit. | **UI:** Investigation appears in table.<br>**API:** `POST /api/investigations` returns `201 Created`.<br>**DB:** New row in `dbo.Investigations` **and** `dbo.Incidents.Status` updated to `'Investigating'`. | | Not Run |
| **TC-INV-02** | Investigations / Missing Incident | Medium | On `/investigations`. | 1. `POST /api/investigations` with non-existent `incidentCode: "INC-0000"`. | **UI:** Error banner displayed.<br>**API:** Returns `404 Not Found`.<br>**DB:** Transaction rolled back; no partial insert. | | Not Run |
| **TC-INV-03** | Investigations / Updates | Medium | Investigation exists. | 1. Open `/investigations/[id]`.<br>2. Add an investigation note/update. | **UI:** Note appears in timeline.<br>**API:** Returns `201 Created`.<br>**DB:** Row inserted into `dbo.InvestigationUpdates`. | | Not Run |

---

## 6. Assets

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-AST-01** | Assets / Create | High | On `/assets`. | 1. Click **+ Add Asset**.<br>2. Enter Name, Type, IP, Owner, Criticality, Status.<br>3. Submit. | **UI:** Asset appears in table.<br>**API:** `POST /api/assets` returns `201 Created`.<br>**DB:** `SELECT TOP 5 * FROM dbo.Assets ORDER BY AssetID DESC` shows new row. | | Not Run |
| **TC-AST-02** | Assets / Validation | Medium | `POST /api/assets` called without `assetCode` or `assetName`. | 1. Send `POST /api/assets` with `{}`. | **UI:** Error shown.<br>**API:** Returns `400 Bad Request`.<br>**DB:** No row inserted. | | Not Run |
| **TC-AST-03** | Assets / Persistence | High | `TC-AST-01` completed. | 1. Reload `/assets`. | **UI:** Asset remains in table.<br>**API:** `GET /api/assets` returns `200 OK`.<br>**DB:** Row present in `dbo.Assets`. | | Not Run |

---

## 7. Team Management & Roles

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-TEAM-01** | Team / List Members | High | `dbo.Users` and `dbo.Roles` seeded. | 1. Navigate to `/team`. | **UI:** Displays team members with roles & active status.<br>**API:** `GET /api/team` returns `200 OK`.<br>**DB:** Matches `dbo.Users` joined with `dbo.Roles`. | | Not Run |
| **TC-TEAM-02** | Team / Filter by Role | Low | Multiple roles exist. | 1. Select `Admin` or `Analyst` in role filter. | **UI:** List filters to matching role.<br>**API:** `GET /api/team` returns `200 OK`.<br>**DB:** Matches `dbo.Roles.RoleName`. | | Not Run |

---

## 8. Audit Logs & Notifications

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-AUD-01** | Audit Logs / Read-Only | High | `dbo.AuditLogs` table exists. | 1. Navigate to `/audit-logs`. | **UI:** Displays audit trail without edit/delete buttons.<br>**API:** `GET /api/audit-logs` returns `200 OK`.<br>**DB:** Matches `dbo.AuditLogs`. | | Not Run |
| **TC-AUD-02** | Notifications / Read | Medium | `dbo.Notifications` table exists. | 1. Check notification bell / feed. | **UI:** Displays unread/read notifications.<br>**API:** Returns `200 OK`.<br>**DB:** Matches `dbo.Notifications`. | | Not Run |

---

## 9. Settings

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-SET-01** | Settings / Page Load | Low | Logged in. | 1. Navigate to `/settings`. | **UI:** Settings page loads cleanly with no console/API errors.<br>**API:** N/A or `200 OK`.<br>**DB:** No errors. | | Not Run |

---

## 10. API Health & Status Codes

| Test Case ID | Module / Jira Area | Priority | Preconditions | Steps to Execute | Expected Result (UI + API + DB) | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-API-01** | API / Health Check | High | SQL Server running & `.env.local` configured. | 1. `GET http://localhost:3000/api/health`. | **API:** Returns `200 OK` with `{"ok":true}`.<br>**DB:** `SELECT 1 AS ok` succeeds. | | Not Run |
| **TC-API-02** | API / All GET Routes | High | App running. | 1. Call `GET` on `/api/health`, `/api/threats`, `/api/assets`, `/api/incidents`, `/api/investigations`, `/api/audit-logs`, `/api/dashboard`, `/api/team`. | **API:** All 8 endpoints return `200 OK`.<br>**DB:** All queries execute without `Invalid object name` or `Invalid column name`. | | Not Run |
| **TC-API-03** | API / 400 Bad Request | Medium | App running. | 1. `POST /api/threats` with `{}`.<br>2. `POST /api/assets` with `{}`. | **API:** Both return `400 Bad Request` with JSON `{ error }`.<br>**DB:** No rows inserted. | | Not Run |
| **TC-API-04** | API / 404 Not Found | Medium | App running. | 1. `POST /api/investigations` with `{"title":"Test","incidentCode":"INC-DOES-NOT-EXIST"}`. | **API:** Returns `404 Not Found` with JSON `{ error }`.<br>**DB:** No rows inserted. | | Not Run |
