# Project Proposal & Design Review: SQL Server

**BSCS Database Management Systems • Project Proposal & Design Review**  
**Project Name:** ThreatTrace – Cyber Threat Intelligence & Security Incident Management System  
**Target DBMS:** Microsoft SQL Server (`ThreatTraceDB`) managed via SQL Server Management Studio (SSMS)  
**Application Stack:** Next.js (React, JavaScript), Tailwind CSS, Lucide React, Next.js API Routes / Route Handlers  
**Planned Hosting:** MonsterASP.NET (SQL Server database & application hosting as applicable)  
**Version Control:** Git and GitHub  

| Team Member | Student ID |
| :--- | :--- |
| Raffay Sharjeel | `IU05-0125-0347` |
| Khawaja Shadan Shakil | `IU05-0125-0269` |

---

## 1. Project Idea

Security teams often track incidents, affected devices, suspicious indicators, and investigation notes across disconnected spreadsheets and emails. This fragmentation breaks traceability—making it hard to identify which assets an incident impacted, which Indicators of Compromise (IoCs) recur across cases, or which user modified a record.

**ThreatTrace** is an academic **Cyber Threat Intelligence & Security Incident Management System** that centralizes these workflows on a normalized **Microsoft SQL Server (`ThreatTraceDB`)** database. Developed for a BSCS Database Management Systems (DBMS) course, it demonstrates Third Normal Form (3NF) modeling, referential integrity, indexing, and role-based access control.

> **Academic Scope Clarification:** ThreatTrace is an academic records-management system, not an autonomous commercial SIEM/SOAR platform. It manages structured data submitted by authorized users and does **not** perform real-time threat detection, automated malware analysis, packet inspection, or network scanning.

---

## 2. Project Description

ThreatTrace connects a Next.js (JavaScript) web interface styled with Tailwind CSS and Lucide React icons to server-side Next.js API Route Handlers backed by `ThreatTraceDB`. Authorized users manage security records across nine core operational capabilities:

- **Asset Management:** Maintain organizational servers, workstations, network devices, applications, and databases.
- **IoC Tracking:** Store and categorize IP addresses, domains, URLs, file hashes, and emails via `IndicatorTypes` and `Indicators`.
- **Threat Reports:** Record user-submitted threat reports with optional linkage to tracked IoCs.
- **Incident Management:** Create, filter, assign, and update security incidents.
- **Asset & IoC Association:** Link incidents to affected assets (`IncidentAssets`) and related IoCs (`IncidentIndicators`).
- **Investigation Tracking:** Assign formal investigations to analysts and log chronological progress updates (`InvestigationUpdates`).
- **User, Audit & Notification Governance:** Enforce role assignments (`Roles`, `Users`), log key actions (`AuditLogs`), and store user alerts (`Notifications`).

| Module / Area | Application-Managed Scope | Excluded (Automated Detection) |
| :--- | :--- | :--- |
| **Threat Intelligence** | Manual/structured IoC CRUD, severity, confidence, and filtering | Live threat-feed scraping or automated firewall blocking |
| **Incidents & Assets** | Incident logging, analyst assignment, and M:N asset/IoC linking | Automated IDS/IPS alerts or endpoint telemetry agents |
| **Investigations** | Case assignment and timestamped analyst update history | Automated malware sandboxing or binary execution |
| **Governance** | Application-level `AuditLogs` and database-stored `Notifications` | Real-time OS/firewall syslog or SIEM correlation |

---

## 3. Project Objectives

1. **3NF Relational Design:** Model all cybersecurity entities across 13 normalized SQL Server tables with zero repeating groups or redundant columns.
2. **Database Integrity:** Enforce surrogate/composite primary keys, foreign keys with explicit delete rules, `UNIQUE` constraints, `CHECK` constraints, and `DEFAULT` values.
3. **Parameterized Full-Stack CRUD:** Connect Next.js Route Handlers to `ThreatTraceDB` using parameterized T-SQL queries.
4. **Role-Based Security & Traceability:** Apply password hashing, RBAC (`Admin`, `Analyst`, `Reporter`), server-side validation, and audit logging.
5. **Deployment Readiness:** Prepare `ThreatTraceDB` for SSMS management and MonsterASP.NET hosting with protected environment secrets.

---

## 4. Project Scope and Features

| Technology Layer | Confirmed Selection |
| :--- | :--- |
| **Frontend** | Next.js (React), JavaScript (no TypeScript), Tailwind CSS, Lucide React |
| **Backend** | Next.js API Routes / Route Handlers |
| **Database & Management** | Microsoft SQL Server (`ThreatTraceDB`) via SQL Server Management Studio (SSMS) |
| **Hosting & Version Control** | MonsterASP.NET (SQL Server & hosting as applicable); Git and GitHub |

- **In Scope:** Authentication (Login/Register), Dashboard metrics, IoC management, Incident CRUD, Investigation tracking, Asset inventory, Team/Role administration, Audit Logs, Settings, and a 13-table SQL Server backend schema.
- **Out of Scope:** Live packet sniffing, automated port scanning, malware detonation, and external SIEM log ingestion.

---

## 5. Project UI and Figma Prototype

- **Figma Design:** https://www.figma.com/design/THJG3v5KVmdHriJuylKZgj/Untitled?node-id=0-1&t=2Bd6luckR9nq0dft-1
- **Figma Prototype:** https://www.figma.com/proto/THJG3v5KVmdHriJuylKZgj/Untitled?node-id=5-3&p=f&t=Hg5DIfdjfpIxii8d-1&scaling=scale-down&content-scaling=fixed&page-id=0%3A1&starting-point-node-id=5%3A3&show-proto-sidebar=1

**Primary User Flow:** `Login → Dashboard → Select Module → View Records → Add / Edit / Delete → Save Changes`

| No. | Implemented Screen | Purpose & User Actions |
| :---: | :--- | :--- |
| 1 | **Login** | Authenticates registered users with email and password before workspace entry. |
| 2 | **Register** | Registers new user accounts with role selection and client/server validation. |
| 3 | **Dashboard** | Summarizes security KPIs, threat trends, recent incidents, and recent activity. |
| 4 | **Threat Intelligence** | Manages IoCs (IPs, domains, URLs, file hashes, emails) with search and severity/type filters. |
| 5 | **Incidents** | Creates, edits, filters, and deletes security incident records via modal workflows. |
| 6 | **Investigations** | Tracks investigation cases, linked `IncidentID` values, analyst assignments, and status updates. |
| 7 | **Assets** | Maintains organizational assets (servers, workstations, network devices, apps, databases) and criticality. |
| 8 | **Team Management** | Allows Admins to manage team members, roles (`Admin`, `Analyst`, `Reporter`), and active status. |
| 9 | **Audit Logs** | Displays a read-only chronological record of user and system actions for accountability. |
| 10 | **Settings** | Manages user profile information and basic application preferences. |

> **Note:** Header search and notification alerts are integrated into the dashboard top bar, while supporting entities (`ThreatReports`, `IncidentAssets`, `IncidentIndicators`, `InvestigationUpdates`, and `Notifications`) are modeled in the 13-table SQL Server schema for backend persistence.

### Screenshot & Prototype Verification Checklist

Use this checklist before final submission to verify that all 10 UI screens match the Figma prototype and backend API contracts:

- [ ] **1. Login:** Email/password validation, error feedback, and redirect to Dashboard on success.
- [ ] **2. Register:** Role selection (`Admin`, `Analyst`, `Reporter`), password strength/confirmation, and duplicate-email handling.
- [ ] **3. Dashboard:** KPI cards, recent incidents table, recent activity feed, and top-bar notification bell.
- [ ] **4. Threat Intelligence:** IoC table with search bar, `IndicatorType` filter, `Severity` filter, and Add/Edit IoC modal.
- [ ] **5. Incidents:** Incident list with status/severity badges, `AssignedToUserID` selector, and linked Assets/IoCs modal.
- [ ] **6. Investigations:** Case list linked to `IncidentID`, assigned analyst view, and chronological `InvestigationUpdates` timeline.
- [ ] **7. Assets:** Asset inventory table with `AssetCode`, `AssetType`, `Criticality`, `Status`, and CRUD modal.
- [ ] **8. Team Management:** Admin-only user table with role assignment dropdown and `IsActive` toggle.
- [ ] **9. Audit Logs:** Read-only chronological log table showing `UserID`, `ActionType`, `EntityName`, and `CreatedAt`.
- [ ] **10. Settings:** Profile update form (`FullName`, `Department`) and password-change/preference controls.

---

## 6. Project ERD – 13 Core Tables

`ThreatTraceDB` comprises **13 normalized tables** in Third Normal Form (3NF). Many-to-many relationships use composite-key junction tables (`IncidentAssets`, `IncidentIndicators`), optional links use nullable FKs only where required, and no multi-valued columns exist.

```mermaid
erDiagram
    Roles ||--o{ Users : "1:M assigns"
    Users ||--o{ Incidents : "1:M creates (CreatedByUserID)"
    Users ||--o{ Incidents : "0..1:M assigned (AssignedToUserID)"
    Users ||--o{ ThreatReports : "1:M submits"
    Users ||--o{ Investigations : "1:M leads (AssignedAnalystID)"
    Users ||--o{ InvestigationUpdates : "1:M posts"
    Users ||--o{ AuditLogs : "1:M generates"
    Users ||--o{ Notifications : "1:M receives"

    IndicatorTypes ||--o{ Indicators : "1:M categorizes"
    Indicators ||--o{ ThreatReports : "0..1:M referenced by"
    Indicators ||--o{ IncidentIndicators : "1:M linked"

    Incidents ||--o{ IncidentAssets : "1:M impacts"
    Assets ||--o{ IncidentAssets : "1:M affected in"
    Incidents ||--o{ IncidentIndicators : "1:M involves"
    Incidents ||--o{ Investigations : "1:M spawns"
    Investigations ||--o{ InvestigationUpdates : "1:M tracks"
```

*Figure 1: ThreatTrace 13-Table Normalized Entity-Relationship Diagram (3NF).*

| No. | Table | Primary Key | Foreign Keys | Purpose & Cardinality Rationale |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `Roles` | `RoleID` | None | System roles (`Admin`, `Analyst`, `Reporter`). `Roles` 1:M `Users`. |
| 2 | `Users` | `UserID` | `RoleID` → `Roles(RoleID)` | User accounts, hashed passwords, and role links across all modules. |
| 3 | `Assets` | `AssetID` | None | Organizational infrastructure inventory. `Assets` M:N `Incidents`. |
| 4 | `IndicatorTypes` | `IndicatorTypeID` | None | Lookup for IoC categories (`IP Address`, `Domain`, `URL`, `File Hash`, `Email`). 1:M `Indicators`. |
| 5 | `Indicators` | `IndicatorID` | `IndicatorTypeID` → `IndicatorTypes(IndicatorTypeID)` | Stores IoCs, severity, and confidence score; M:N with `Incidents`. |
| 6 | `ThreatReports` | `ThreatReportID` | `SubmittedByUserID` → `Users(UserID)`, `IndicatorID` (NULL) → `Indicators(IndicatorID)` | User-submitted threat reports; optional FK when linked to a specific IoC. |
| 7 | `Incidents` | `IncidentID` | `CreatedByUserID` → `Users(UserID)`, `AssignedToUserID` (NULL) → `Users(UserID)` | Security incidents; mandatory creator (1:M) and optional assignee (0..1:M). |
| 8 | `IncidentAssets` | `(IncidentID, AssetID)` | `IncidentID` → `Incidents(IncidentID)`, `AssetID` → `Assets(AssetID)` | Junction resolving `Incidents` M:N `Assets`; prevents duplicate links. |
| 9 | `IncidentIndicators` | `(IncidentID, IndicatorID)` | `IncidentID` → `Incidents(IncidentID)`, `IndicatorID` → `Indicators(IndicatorID)` | Junction resolving `Incidents` M:N `Indicators`; prevents duplicate links. |
| 10 | `Investigations` | `InvestigationID` | `IncidentID` → `Incidents(IncidentID)`, `AssignedAnalystID` → `Users(UserID)` | Formal investigation cases linked to an incident (1:M) and analyst (1:M). |
| 11 | `InvestigationUpdates` | `UpdateID` | `InvestigationID` → `Investigations(InvestigationID)`, `UpdatedByUserID` → `Users(UserID)` | Chronological analyst notes and status snapshots (1:M from `Investigations`). |
| 12 | `AuditLogs` | `AuditLogID` | `UserID` → `Users(UserID)` | Immutable record of user actions for traceability (`Users` 1:M `AuditLogs`). |
| 13 | `Notifications` | `NotificationID` | `UserID` → `Users(UserID)` | Per-user notifications and read flags (`Users` 1:M `Notifications`). |

### Normalization Verification (1NF, 2NF, 3NF)

- **1NF:** Atomic columns, explicit primary keys, and zero comma-separated lists (multi-asset/IoC links use junction tables).
- **2NF:** Every non-key column depends on the full key, including attributes in composite-key tables (`IncidentAssets`, `IncidentIndicators`).
- **3NF:** No transitive dependencies; lookup metadata resides in `Roles` and `IndicatorTypes`, and counts are computed via SQL queries.

---

## 7. Standardized Database Schema – Microsoft SQL Server (`ThreatTraceDB`)

Rather than embedding raw DDL batches inline, this section presents the standardized **3NF Relational Schema** and **Expected SQL Server Table Specification** for `ThreatTraceDB`. The executable, idempotent T-SQL script is maintained separately at `database/ThreatTraceDB_schema.sql` for SSMS deployment.

### 7.1 Standardized Relational Schema Notation

- `Roles` (**<u>RoleID</u>**, RoleName, Description, CreatedAt)
- `Users` (**<u>UserID</u>**, *RoleID*, FullName, Email, PasswordHash, Department, IsActive, CreatedAt, UpdatedAt)
- `Assets` (**<u>AssetID</u>**, AssetCode, AssetName, AssetType, IPAddress, OwnerName, Criticality, Status, CreatedAt)
- `IndicatorTypes` (**<u>IndicatorTypeID</u>**, TypeName, Description)
- `Indicators` (**<u>IndicatorID</u>**, *IndicatorTypeID*, IndicatorValue, Severity, ConfidenceScore, Source, Status, FirstSeenAt, CreatedAt)
- `ThreatReports` (**<u>ThreatReportID</u>**, *SubmittedByUserID*, *IndicatorID*, Title, Description, SuspectedSeverity, ReviewStatus, SubmittedAt)
- `Incidents` (**<u>IncidentID</u>**, IncidentCode, *CreatedByUserID*, *AssignedToUserID*, Title, Category, Severity, Status, Description, ReportedAt, ResolvedAt)
- `IncidentAssets` (**<u>*IncidentID*</u>**, **<u>*AssetID*</u>**, ImpactLevel, LinkedAt)
- `IncidentIndicators` (**<u>*IncidentID*</u>**, **<u>*IndicatorID*</u>**, AssociationNote, LinkedAt)
- `Investigations` (**<u>InvestigationID</u>**, InvestigationCode, *IncidentID*, *AssignedAnalystID*, Title, Status, Summary, StartedAt, CompletedAt)
- `InvestigationUpdates` (**<u>UpdateID</u>**, *InvestigationID*, *UpdatedByUserID*, UpdateNote, StatusAtUpdate, CreatedAt)
- `AuditLogs` (**<u>AuditLogID</u>**, *UserID*, ActionType, EntityName, EntityRecordID, Details, CreatedAt)
- `Notifications` (**<u>NotificationID</u>**, *UserID*, Title, Message, IsRead, CreatedAt)

*Legend: **<u>Bold Underlined</u>** = Primary Key (PK); *Italicized* = Foreign Key (FK).*

### 7.2 Expected SQL Server Schema Specification & Integrity Rules

| Table | Columns & SQL Server Data Types | Keys, `REFERENCES`, `UNIQUE` & `CHECK` Constraints | `DEFAULT` Values & `ON DELETE` Rules |
| :--- | :--- | :--- | :--- |
| `dbo.Roles` | `RoleID INT IDENTITY(1,1) NOT NULL`<br>`RoleName NVARCHAR(50) NOT NULL`<br>`Description NVARCHAR(255) NULL`<br>`CreatedAt DATETIME2(0) NOT NULL` | **PK:** `RoleID`<br>**UQ:** `RoleName`<br>**CK:** `RoleName IN ('Admin', 'Analyst', 'Reporter')` | `CreatedAt`: `SYSUTCDATETIME()`<br>(Parent lookup table) |
| `dbo.Users` | `UserID INT IDENTITY(1,1) NOT NULL`<br>`RoleID INT NOT NULL`<br>`FullName NVARCHAR(100) NOT NULL`<br>`Email NVARCHAR(150) NOT NULL`<br>`PasswordHash NVARCHAR(255) NOT NULL`<br>`Department NVARCHAR(100) NULL`<br>`IsActive BIT NOT NULL`<br>`CreatedAt DATETIME2(0) NOT NULL`<br>`UpdatedAt DATETIME2(0) NOT NULL` | **PK:** `UserID`<br>**FK:** `RoleID REFERENCES dbo.Roles(RoleID)`<br>**UQ:** `Email` | `IsActive`: `1`<br>`CreatedAt`, `UpdatedAt`: `SYSUTCDATETIME()`<br>`RoleID` FK: `ON DELETE NO ACTION` |
| `dbo.Assets` | `AssetID INT IDENTITY(1,1) NOT NULL`<br>`AssetCode NVARCHAR(30) NOT NULL`<br>`AssetName NVARCHAR(120) NOT NULL`<br>`AssetType NVARCHAR(50) NOT NULL`<br>`IPAddress NVARCHAR(45) NULL`<br>`OwnerName NVARCHAR(100) NULL`<br>`Criticality NVARCHAR(20) NOT NULL`<br>`Status NVARCHAR(20) NOT NULL`<br>`CreatedAt DATETIME2(0) NOT NULL` | **PK:** `AssetID`<br>**UQ:** `AssetCode`<br>**CK:** `AssetType IN ('Server', 'Workstation', 'Network Device', 'Application', 'Database')`<br>**CK:** `Criticality IN ('Low', 'Medium', 'High', 'Critical')`<br>**CK:** `Status IN ('Active', 'Inactive', 'Decommissioned', 'Under Maintenance')` | `Criticality`: `'Medium'`<br>`Status`: `'Active'`<br>`CreatedAt`: `SYSUTCDATETIME()` |
| `dbo.IndicatorTypes` | `IndicatorTypeID INT IDENTITY(1,1) NOT NULL`<br>`TypeName NVARCHAR(50) NOT NULL`<br>`Description NVARCHAR(255) NULL` | **PK:** `IndicatorTypeID`<br>**UQ:** `TypeName`<br>**CK:** `TypeName IN ('IP Address', 'Domain', 'URL', 'File Hash', 'Email')` | Standard reference lookup (no defaults required) |
| `dbo.Indicators` | `IndicatorID INT IDENTITY(1,1) NOT NULL`<br>`IndicatorTypeID INT NOT NULL`<br>`IndicatorValue NVARCHAR(500) NOT NULL`<br>`Severity NVARCHAR(20) NOT NULL`<br>`ConfidenceScore DECIMAL(5,2) NOT NULL`<br>`Source NVARCHAR(100) NOT NULL`<br>`Status NVARCHAR(20) NOT NULL`<br>`FirstSeenAt DATETIME2(0) NOT NULL`<br>`CreatedAt DATETIME2(0) NOT NULL` | **PK:** `IndicatorID`<br>**FK:** `IndicatorTypeID REFERENCES dbo.IndicatorTypes(IndicatorTypeID)`<br>**UQ:** `(IndicatorTypeID, IndicatorValue)`<br>**CK:** `Severity IN ('Low', 'Medium', 'High', 'Critical')`<br>**CK:** `ConfidenceScore BETWEEN 0.00 AND 100.00`<br>**CK:** `Status IN ('Active', 'Retired', 'False Positive')` | `Severity`: `'Medium'`<br>`ConfidenceScore`: `50.00`<br>`Status`: `'Active'`<br>`FirstSeenAt`, `CreatedAt`: `SYSUTCDATETIME()`<br>`IndicatorTypeID` FK: `ON DELETE NO ACTION` |
| `dbo.ThreatReports` | `ThreatReportID INT IDENTITY(1,1) NOT NULL`<br>`SubmittedByUserID INT NOT NULL`<br>`IndicatorID INT NULL`<br>`Title NVARCHAR(200) NOT NULL`<br>`Description NVARCHAR(MAX) NOT NULL`<br>`SuspectedSeverity NVARCHAR(20) NOT NULL`<br>`ReviewStatus NVARCHAR(30) NOT NULL`<br>`SubmittedAt DATETIME2(0) NOT NULL` | **PK:** `ThreatReportID`<br>**FK:** `SubmittedByUserID REFERENCES dbo.Users(UserID)`<br>**FK:** `IndicatorID REFERENCES dbo.Indicators(IndicatorID)`<br>**CK:** `SuspectedSeverity IN ('Low', 'Medium', 'High', 'Critical')`<br>**CK:** `ReviewStatus IN ('Pending', 'Under Review', 'Verified', 'Dismissed')` | `SuspectedSeverity`: `'Medium'`<br>`ReviewStatus`: `'Pending'`<br>`SubmittedAt`: `SYSUTCDATETIME()`<br>`SubmittedByUserID` FK: `ON DELETE NO ACTION`<br>`IndicatorID` FK: `ON DELETE SET NULL` |
| `dbo.Incidents` | `IncidentID INT IDENTITY(1,1) NOT NULL`<br>`IncidentCode NVARCHAR(30) NOT NULL`<br>`CreatedByUserID INT NOT NULL`<br>`AssignedToUserID INT NULL`<br>`Title NVARCHAR(200) NOT NULL`<br>`Category NVARCHAR(80) NOT NULL`<br>`Severity NVARCHAR(20) NOT NULL`<br>`Status NVARCHAR(30) NOT NULL`<br>`Description NVARCHAR(MAX) NOT NULL`<br>`ReportedAt DATETIME2(0) NOT NULL`<br>`ResolvedAt DATETIME2(0) NULL` | **PK:** `IncidentID`<br>**UQ:** `IncidentCode`<br>**FK:** `CreatedByUserID REFERENCES dbo.Users(UserID)`<br>**FK:** `AssignedToUserID REFERENCES dbo.Users(UserID)`<br>**CK:** `Severity IN ('Low', 'Medium', 'High', 'Critical')`<br>**CK:** `Status IN ('Open', 'In Progress', 'Contained', 'Resolved', 'Closed')` | `Severity`: `'Medium'`<br>`Status`: `'Open'`<br>`ReportedAt`: `SYSUTCDATETIME()`<br>Both User FKs: `ON DELETE NO ACTION` |
| `dbo.IncidentAssets` | `IncidentID INT NOT NULL`<br>`AssetID INT NOT NULL`<br>`ImpactLevel NVARCHAR(20) NOT NULL`<br>`LinkedAt DATETIME2(0) NOT NULL` | **PK:** `(IncidentID, AssetID)`<br>**FK:** `IncidentID REFERENCES dbo.Incidents(IncidentID)`<br>**FK:** `AssetID REFERENCES dbo.Assets(AssetID)`<br>**CK:** `ImpactLevel IN ('Low', 'Moderate', 'High', 'Critical')` | `ImpactLevel`: `'Moderate'`<br>`LinkedAt`: `SYSUTCDATETIME()`<br>`IncidentID` FK: `ON DELETE CASCADE`<br>`AssetID` FK: `ON DELETE NO ACTION` |
| `dbo.IncidentIndicators` | `IncidentID INT NOT NULL`<br>`IndicatorID INT NOT NULL`<br>`AssociationNote NVARCHAR(255) NULL`<br>`LinkedAt DATETIME2(0) NOT NULL` | **PK:** `(IncidentID, IndicatorID)`<br>**FK:** `IncidentID REFERENCES dbo.Incidents(IncidentID)`<br>**FK:** `IndicatorID REFERENCES dbo.Indicators(IndicatorID)` | `LinkedAt`: `SYSUTCDATETIME()`<br>`IncidentID` FK: `ON DELETE CASCADE`<br>`IndicatorID` FK: `ON DELETE NO ACTION` |
| `dbo.Investigations` | `InvestigationID INT IDENTITY(1,1) NOT NULL`<br>`InvestigationCode NVARCHAR(30) NOT NULL`<br>`IncidentID INT NOT NULL`<br>`AssignedAnalystID INT NOT NULL`<br>`Title NVARCHAR(200) NOT NULL`<br>`Status NVARCHAR(30) NOT NULL`<br>`Summary NVARCHAR(MAX) NULL`<br>`StartedAt DATETIME2(0) NOT NULL`<br>`CompletedAt DATETIME2(0) NULL` | **PK:** `InvestigationID`<br>**UQ:** `InvestigationCode`<br>**FK:** `IncidentID REFERENCES dbo.Incidents(IncidentID)`<br>**FK:** `AssignedAnalystID REFERENCES dbo.Users(UserID)`<br>**CK:** `Status IN ('Open', 'Active', 'Pending Review', 'Closed')` | `Status`: `'Open'`<br>`StartedAt`: `SYSUTCDATETIME()`<br>Both FKs: `ON DELETE NO ACTION` (preserves case history) |
| `dbo.InvestigationUpdates` | `UpdateID INT IDENTITY(1,1) NOT NULL`<br>`InvestigationID INT NOT NULL`<br>`UpdatedByUserID INT NOT NULL`<br>`UpdateNote NVARCHAR(MAX) NOT NULL`<br>`StatusAtUpdate NVARCHAR(30) NOT NULL`<br>`CreatedAt DATETIME2(0) NOT NULL` | **PK:** `UpdateID`<br>**FK:** `InvestigationID REFERENCES dbo.Investigations(InvestigationID)`<br>**FK:** `UpdatedByUserID REFERENCES dbo.Users(UserID)`<br>**CK:** `StatusAtUpdate IN ('Open', 'Active', 'Pending Review', 'Closed')` | `CreatedAt`: `SYSUTCDATETIME()`<br>Both FKs: `ON DELETE NO ACTION` |
| `dbo.AuditLogs` | `AuditLogID INT IDENTITY(1,1) NOT NULL`<br>`UserID INT NOT NULL`<br>`ActionType NVARCHAR(50) NOT NULL`<br>`EntityName NVARCHAR(60) NOT NULL`<br>`EntityRecordID NVARCHAR(50) NULL`<br>`Details NVARCHAR(500) NULL`<br>`CreatedAt DATETIME2(0) NOT NULL` | **PK:** `AuditLogID`<br>**FK:** `UserID REFERENCES dbo.Users(UserID)` | `CreatedAt`: `SYSUTCDATETIME()`<br>`UserID` FK: `ON DELETE NO ACTION` (immutable audit trail) |
| `dbo.Notifications` | `NotificationID INT IDENTITY(1,1) NOT NULL`<br>`UserID INT NOT NULL`<br>`Title NVARCHAR(150) NOT NULL`<br>`Message NVARCHAR(500) NOT NULL`<br>`IsRead BIT NOT NULL`<br>`CreatedAt DATETIME2(0) NOT NULL` | **PK:** `NotificationID`<br>**FK:** `UserID REFERENCES dbo.Users(UserID)` | `IsRead`: `0`<br>`CreatedAt`: `SYSUTCDATETIME()`<br>`UserID` FK: `ON DELETE CASCADE` |

**Indexing Strategy:** Non-clustered indexes are defined on foreign keys and frequent filter columns (`Users(RoleID)`, `Indicators(IndicatorTypeID, Status, Severity)`, `Incidents(Status, Severity, ReportedAt DESC)`, `Investigations(IncidentID, Status)`, `AuditLogs(UserID, CreatedAt DESC)`, and `Notifications(UserID, IsRead, CreatedAt DESC)`), alongside filtered indexes on nullable columns (`ThreatReports(IndicatorID) WHERE IndicatorID IS NOT NULL`, `Incidents(AssignedToUserID) WHERE AssignedToUserID IS NOT NULL`).

---

## 8. Project Use Case Diagram

```mermaid
flowchart LR
    subgraph Actors
        Admin(["Admin"])
        Analyst(["Security Analyst"])
        Reporter(["Reporter"])
    end

    subgraph Boundary["ThreatTrace System Boundary"]
        UC1(["Manage Users & Roles"])
        UC2(["Manage Assets"])
        UC3(["Manage Threats & Incidents"])
        UC4(["View Audit Logs & Settings"])
        UC5(["Assign / Update Investigations"])
        UC6(["Review IoCs & Threat Reports"])
        UC7(["Update Incident Status"])
        UC8(["Add Investigation Updates"])
        UC9(["View Relevant Assets"])
        UC10(["Submit Threat Report"])
        UC11(["Report Security Incident"])
        UC12(["View Own Report Status"])
        UC13(["Receive Notifications"])
    end

    Admin --> UC1
    Admin --> UC2
    Admin --> UC3
    Admin --> UC4
    Admin --> UC5

    Analyst --> UC5
    Analyst --> UC6
    Analyst --> UC7
    Analyst --> UC8
    Analyst --> UC9

    Reporter --> UC10
    Reporter --> UC11
    Reporter --> UC12
    Reporter --> UC13
```

*Figure 2: ThreatTrace Use Case Diagram for Admin, Security Analyst, and Reporter roles.*

- **Admin:** Manages users/roles, assets, threats, incidents, investigation assignments, audit logs, and settings.
- **Security Analyst:** Reviews IoCs/reports, manages assigned incidents and relevant assets, and logs investigation progress.
- **Reporter:** Submits threat reports, logs security incidents, checks submitted report status, and receives notifications.

### Core Use Case Flows

1. **Submit a Threat Report:** Reporter submits title, description, suspected severity, and optional `IndicatorID` → backend validates session, sets `ReviewStatus = 'Pending'`, inserts into `dbo.ThreatReports`, logs to `dbo.AuditLogs`, and notifies reviewers via `dbo.Notifications`.
2. **Create and Assign an Investigation:** Admin or Analyst selects an incident, provides investigation title/summary, and chooses an analyst → backend verifies foreign keys, inserts into `dbo.Investigations` (`Status = 'Open'`), records an audit entry, and alerts the analyst.
3. **Update Incident & Record Investigation Progress:** Analyst updates incident status and submits a progress note → backend updates `dbo.Incidents` and `dbo.Investigations`, appends a row to `dbo.InvestigationUpdates`, and records the action in `dbo.AuditLogs`.

---

## 9. Project Work Division (Balanced for Viva & Execution)

Responsibilities are balanced across both members so each student leads a primary technical pillar while sharing database modeling, SQL query writing, API integration, and UI work—preventing workload bottlenecks and ensuring full viva readiness for both members.

| Team Member | Student ID | Balanced Module & Technical Responsibilities |
| :--- | :--- | :--- |
| **Raffay Sharjeel**<br>*(Frontend Lead & Core Ops DB)* | `IU05-0125-0347` | • **UI & Frontend Architecture:** Next.js (JavaScript) layout, Tailwind CSS styling, Figma alignment, and Dashboard/Auth pages (`Login`, `Register`, `Dashboard`, `Incidents`, `Investigations`)<br>• **Database & SQL Ownership (Ops Tables):** Schema, constraints, and parameterized SQL/API handlers for `Roles`, `Users`, `Incidents`, `IncidentAssets`, `IncidentIndicators`, and `Investigations`<br>• **Testing & Integration:** Frontend–API integration and operational workflow validation |
| **Khawaja Shadan Shakil**<br>*(Database Lead & Governance UI)* | `IU05-0125-0269` | • **Database Architecture & Hosting:** Overall `ThreatTraceDB` 3NF normalization, SSMS deployment, indexing strategy, and MonsterASP.NET connection configuration<br>• **Database & SQL Ownership (Intel & Audit Tables):** Schema, constraints, and parameterized SQL/API handlers for `Assets`, `IndicatorTypes`, `Indicators`, `ThreatReports`, `InvestigationUpdates`, `AuditLogs`, and `Notifications`<br>• **UI & Validation:** Module pages and integration for `Assets`, `Threat Intelligence`, `Team Management`, `Audit Logs`, and `Settings` |
| **Shared Responsibilities** | Both Members | • Requirements analysis, 13-table ERD verification, and relational schema review<br>• End-to-end CRUD testing, SQL query debugging, security/RBAC checks, and viva preparation<br>• Final proposal, design documentation, and project presentation |

---

## 10. System Architecture

ThreatTrace follows a strict three-tier architecture; the browser interacts solely with the Next.js application and never connects directly to SQL Server:

```mermaid
flowchart LR
    A["User Browser<br/>(HTTPS Client Session)"] --> B["Next.js Frontend<br/>(React, JS, Tailwind CSS, Lucide)"]
    B --> C["Next.js API Routes<br/>(Auth, RBAC, Validation, mssql)"]
    C --> D[("SQL Server<br/>ThreatTraceDB<br/>13 Tables & Constraints")]
```

*Figure 3: Three-Tier Architecture (Frontend → Next.js API Route Handlers → Microsoft SQL Server).*

- **Frontend:** Renders dark cybersecurity interfaces, filters, and modal forms; communicates only with Next.js endpoints.
- **Backend:** Enforces authentication, RBAC, server-side input validation, business logic, and parameterized database queries.
- **Database:** Persists all 13 tables in `ThreatTraceDB`, guaranteeing relational, domain, and uniqueness constraints.

---

## 11. Hosting and Deployment – MonsterASP.NET

- **Database & Management:** Microsoft SQL Server (`ThreatTraceDB`) is planned for **MonsterASP.NET** (subject to the chosen plan's remote-access and hosting support) and managed via **SSMS**.
- **Server-Side Connectivity:** Next.js API routes connect using the `mssql` driver with connection pooling, parameterized queries, and encrypted TLS (`encrypt: true`) where supported. Actual server values are retrieved from the hosting control panel and verified before deployment.
- **Secret Hygiene:** Store local secrets in `.env.local`, configure production variables in the hosting panel, never commit credentials to GitHub, and never prefix secrets with `NEXT_PUBLIC_`.

```env
DB_SERVER=your_monsterasp_server
DB_PORT=1433
DB_NAME=ThreatTraceDB
DB_USER=your_database_username
DB_PASSWORD=your_database_password
```

---

## 12. Security and Database Integrity

- **Password Hashing:** Passwords are stored exclusively as salted cryptographic hashes in `Users.PasswordHash`.
- **Role-Based Access Control (RBAC):** API handlers verify the caller's role (`Admin`, `Analyst`, `Reporter`) on every protected request.
- **Validation & Parameterized Queries:** Server-side schema validation and typed SQL parameters prevent invalid payloads and SQL injection.
- **History & Domain Protection:** `ON DELETE NO ACTION` preserves audit/investigation records, while `UNIQUE`, composite PKs, and `CHECK` constraints enforce valid data inside SQL Server.

---

## 13. Expected Outcomes

1. A verified Microsoft SQL Server database (`ThreatTraceDB`) implementing 13 normalized (3NF) tables, constraints, and indexes.
2. A responsive Next.js (JavaScript) and Tailwind CSS application covering all implemented operational and governance modules.
3. Secure Next.js API Route Handlers executing parameterized CRUD and relational joins across incidents, assets, IoCs, and investigations.
4. Enforced RBAC, hashed credentials, server-side validation, and audit logging across user roles.
5. A MonsterASP.NET-ready deployment configuration with protected credentials and clean Git/GitHub version control.

---

## 14. Conclusion

**ThreatTrace** demonstrates how normalized relational database design brings structure and accountability to cybersecurity incident and threat-intelligence tracking. By organizing 13 core tables in `ThreatTraceDB` under strict 3NF and referential integrity rules—and exposing them safely through Next.js API Route Handlers—the project meets BSCS DBMS academic standards while providing a balanced, deployment-ready foundation for both team members.

---

## Appendix: Exporting to DOCX / PDF for Submission

- **Using Pandoc (recommended for DOCX/PDF):**
  ```powershell
  pandoc docs/ThreatTrace_Project_Proposal_and_Design_Review_Revised.md -o ThreatTrace_Project_Proposal_and_Design_Review_Revised.docx
  ```
- **Using VS Code:** Open `docs/ThreatTrace_Project_Proposal_and_Design_Review_Revised.md` with a Markdown Preview / Markdown PDF extension (with Mermaid support enabled) and export directly to PDF.
