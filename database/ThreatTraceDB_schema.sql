/*
===============================================================================
  ThreatTraceDB - Idempotent Microsoft SQL Server Schema & Seed Script
  Target DBMS: Microsoft SQL Server (SSMS / MonsterASP.NET)
  Normalization: Third Normal Form (3NF) - 13 Core Tables
===============================================================================
*/

SET NOCOUNT ON;
GO

-- Optional: Create database if running on a local/dedicated SQL Server instance
-- (Skip or comment out on shared hosting such as MonsterASP.NET where DB is pre-provisioned)
/*
IF DB_ID(N'ThreatTraceDB') IS NULL
BEGIN
    CREATE DATABASE [ThreatTraceDB];
END
GO
USE [ThreatTraceDB];
GO
*/

/* ============================================================================
   1. dbo.Roles
   ============================================================================ */
IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles (
        RoleID      INT IDENTITY(1,1) NOT NULL,
        RoleName    NVARCHAR(50)      NOT NULL,
        Description NVARCHAR(255)     NULL,
        CreatedAt   DATETIME2(0)      NOT NULL CONSTRAINT DF_Roles_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Roles PRIMARY KEY CLUSTERED (RoleID),
        CONSTRAINT UQ_Roles_RoleName UNIQUE (RoleName),
        CONSTRAINT CK_Roles_RoleName CHECK (RoleName IN (N'Admin', N'Analyst', N'Reporter'))
    );
END
GO

/* ============================================================================
   2. dbo.Users
   ============================================================================ */
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        UserID       INT IDENTITY(1,1) NOT NULL,
        RoleID       INT               NOT NULL,
        FullName     NVARCHAR(100)     NOT NULL,
        Email        NVARCHAR(150)     NOT NULL,
        PasswordHash NVARCHAR(255)     NOT NULL,
        Department   NVARCHAR(100)     NULL,
        IsActive     BIT               NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
        CreatedAt    DATETIME2(0)      NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSUTCDATETIME()),
        UpdatedAt    DATETIME2(0)      NOT NULL CONSTRAINT DF_Users_UpdatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserID),
        CONSTRAINT UQ_Users_Email UNIQUE (Email),
        CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleID)
            REFERENCES dbo.Roles (RoleID)
            ON DELETE NO ACTION
    );
END
GO

/* ============================================================================
   3. dbo.Assets
   ============================================================================ */
IF OBJECT_ID(N'dbo.Assets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Assets (
        AssetID     INT IDENTITY(1,1) NOT NULL,
        AssetCode   NVARCHAR(30)      NOT NULL,
        AssetName   NVARCHAR(120)     NOT NULL,
        AssetType   NVARCHAR(50)      NOT NULL,
        IPAddress   NVARCHAR(45)      NULL,
        OwnerName   NVARCHAR(100)     NULL,
        Criticality NVARCHAR(20)      NOT NULL CONSTRAINT DF_Assets_Criticality DEFAULT (N'Medium'),
        Status      NVARCHAR(20)      NOT NULL CONSTRAINT DF_Assets_Status DEFAULT (N'Active'),
        CreatedAt   DATETIME2(0)      NOT NULL CONSTRAINT DF_Assets_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Assets PRIMARY KEY CLUSTERED (AssetID),
        CONSTRAINT UQ_Assets_AssetCode UNIQUE (AssetCode),
        CONSTRAINT CK_Assets_AssetType CHECK (AssetType IN (N'Server', N'Workstation', N'Network Device', N'Application', N'Database')),
        CONSTRAINT CK_Assets_Criticality CHECK (Criticality IN (N'Low', N'Medium', N'High', N'Critical')),
        CONSTRAINT CK_Assets_Status CHECK (Status IN (N'Active', N'Inactive', N'Decommissioned', N'Under Maintenance'))
    );
END
GO

/* ============================================================================
   4. dbo.IndicatorTypes
   ============================================================================ */
IF OBJECT_ID(N'dbo.IndicatorTypes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IndicatorTypes (
        IndicatorTypeID INT IDENTITY(1,1) NOT NULL,
        TypeName        NVARCHAR(50)      NOT NULL,
        Description     NVARCHAR(255)     NULL,

        CONSTRAINT PK_IndicatorTypes PRIMARY KEY CLUSTERED (IndicatorTypeID),
        CONSTRAINT UQ_IndicatorTypes_TypeName UNIQUE (TypeName),
        CONSTRAINT CK_IndicatorTypes_TypeName CHECK (TypeName IN (N'IP Address', N'Domain', N'URL', N'File Hash', N'Email'))
    );
END
GO

/* ============================================================================
   5. dbo.Indicators
   ============================================================================ */
IF OBJECT_ID(N'dbo.Indicators', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Indicators (
        IndicatorID     INT IDENTITY(1,1) NOT NULL,
        IndicatorTypeID INT               NOT NULL,
        IndicatorValue  NVARCHAR(500)     NOT NULL,
        Severity        NVARCHAR(20)      NOT NULL CONSTRAINT DF_Indicators_Severity DEFAULT (N'Medium'),
        ConfidenceScore DECIMAL(5,2)      NOT NULL CONSTRAINT DF_Indicators_ConfidenceScore DEFAULT (50.00),
        Source          NVARCHAR(100)     NOT NULL,
        Status          NVARCHAR(20)      NOT NULL CONSTRAINT DF_Indicators_Status DEFAULT (N'Active'),
        FirstSeenAt     DATETIME2(0)      NOT NULL CONSTRAINT DF_Indicators_FirstSeenAt DEFAULT (SYSUTCDATETIME()),
        CreatedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_Indicators_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Indicators PRIMARY KEY CLUSTERED (IndicatorID),
        CONSTRAINT UQ_Indicators_TypeValue UNIQUE (IndicatorTypeID, IndicatorValue),
        CONSTRAINT FK_Indicators_IndicatorTypes FOREIGN KEY (IndicatorTypeID)
            REFERENCES dbo.IndicatorTypes (IndicatorTypeID)
            ON DELETE NO ACTION,
        CONSTRAINT CK_Indicators_Severity CHECK (Severity IN (N'Low', N'Medium', N'High', N'Critical')),
        CONSTRAINT CK_Indicators_ConfidenceScore CHECK (ConfidenceScore >= 0.00 AND ConfidenceScore <= 100.00),
        CONSTRAINT CK_Indicators_Status CHECK (Status IN (N'Active', N'Retired', N'False Positive'))
    );
END
GO

/* ============================================================================
   6. dbo.ThreatReports
   ============================================================================ */
IF OBJECT_ID(N'dbo.ThreatReports', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ThreatReports (
        ThreatReportID    INT IDENTITY(1,1) NOT NULL,
        SubmittedByUserID INT               NOT NULL,
        IndicatorID       INT               NULL,
        Title             NVARCHAR(200)     NOT NULL,
        Description       NVARCHAR(MAX)     NOT NULL,
        SuspectedSeverity NVARCHAR(20)      NOT NULL CONSTRAINT DF_ThreatReports_SuspectedSeverity DEFAULT (N'Medium'),
        ReviewStatus      NVARCHAR(30)      NOT NULL CONSTRAINT DF_ThreatReports_ReviewStatus DEFAULT (N'Pending'),
        SubmittedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_ThreatReports_SubmittedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_ThreatReports PRIMARY KEY CLUSTERED (ThreatReportID),
        CONSTRAINT FK_ThreatReports_Users FOREIGN KEY (SubmittedByUserID)
            REFERENCES dbo.Users (UserID)
            ON DELETE NO ACTION,
        CONSTRAINT FK_ThreatReports_Indicators FOREIGN KEY (IndicatorID)
            REFERENCES dbo.Indicators (IndicatorID)
            ON DELETE SET NULL,
        CONSTRAINT CK_ThreatReports_SuspectedSeverity CHECK (SuspectedSeverity IN (N'Low', N'Medium', N'High', N'Critical')),
        CONSTRAINT CK_ThreatReports_ReviewStatus CHECK (ReviewStatus IN (N'Pending', N'Under Review', N'Verified', N'Dismissed'))
    );
END
GO

/* ============================================================================
   7. dbo.Incidents
   ============================================================================ */
IF OBJECT_ID(N'dbo.Incidents', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Incidents (
        IncidentID       INT IDENTITY(1,1) NOT NULL,
        IncidentCode     NVARCHAR(30)      NOT NULL,
        CreatedByUserID  INT               NOT NULL,
        AssignedToUserID INT               NULL,
        Title            NVARCHAR(200)     NOT NULL,
        Category         NVARCHAR(80)      NOT NULL,
        Severity         NVARCHAR(20)      NOT NULL CONSTRAINT DF_Incidents_Severity DEFAULT (N'Medium'),
        Status           NVARCHAR(30)      NOT NULL CONSTRAINT DF_Incidents_Status DEFAULT (N'Open'),
        Description      NVARCHAR(MAX)     NOT NULL,
        ReportedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_Incidents_ReportedAt DEFAULT (SYSUTCDATETIME()),
        ResolvedAt       DATETIME2(0)      NULL,

        CONSTRAINT PK_Incidents PRIMARY KEY CLUSTERED (IncidentID),
        CONSTRAINT UQ_Incidents_IncidentCode UNIQUE (IncidentCode),
        CONSTRAINT FK_Incidents_CreatedByUser FOREIGN KEY (CreatedByUserID)
            REFERENCES dbo.Users (UserID)
            ON DELETE NO ACTION,
        CONSTRAINT FK_Incidents_AssignedToUser FOREIGN KEY (AssignedToUserID)
            REFERENCES dbo.Users (UserID)
            ON DELETE NO ACTION,
        CONSTRAINT CK_Incidents_Severity CHECK (Severity IN (N'Low', N'Medium', N'High', N'Critical')),
        CONSTRAINT CK_Incidents_Status CHECK (Status IN (N'Open', N'In Progress', N'Contained', N'Resolved', N'Closed'))
    );
END
GO

/* ============================================================================
   8. dbo.IncidentAssets (Junction: Incidents M:N Assets)
   ============================================================================ */
IF OBJECT_ID(N'dbo.IncidentAssets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IncidentAssets (
        IncidentID  INT          NOT NULL,
        AssetID     INT          NOT NULL,
        ImpactLevel NVARCHAR(20) NOT NULL CONSTRAINT DF_IncidentAssets_ImpactLevel DEFAULT (N'Moderate'),
        LinkedAt    DATETIME2(0) NOT NULL CONSTRAINT DF_IncidentAssets_LinkedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_IncidentAssets PRIMARY KEY CLUSTERED (IncidentID, AssetID),
        CONSTRAINT FK_IncidentAssets_Incidents FOREIGN KEY (IncidentID)
            REFERENCES dbo.Incidents (IncidentID)
            ON DELETE CASCADE,
        CONSTRAINT FK_IncidentAssets_Assets FOREIGN KEY (AssetID)
            REFERENCES dbo.Assets (AssetID)
            ON DELETE NO ACTION,
        CONSTRAINT CK_IncidentAssets_ImpactLevel CHECK (ImpactLevel IN (N'Low', N'Moderate', N'High', N'Critical'))
    );
END
GO

/* ============================================================================
   9. dbo.IncidentIndicators (Junction: Incidents M:N Indicators)
   ============================================================================ */
IF OBJECT_ID(N'dbo.IncidentIndicators', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IncidentIndicators (
        IncidentID      INT           NOT NULL,
        IndicatorID     INT           NOT NULL,
        AssociationNote NVARCHAR(255) NULL,
        LinkedAt        DATETIME2(0)  NOT NULL CONSTRAINT DF_IncidentIndicators_LinkedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_IncidentIndicators PRIMARY KEY CLUSTERED (IncidentID, IndicatorID),
        CONSTRAINT FK_IncidentIndicators_Incidents FOREIGN KEY (IncidentID)
            REFERENCES dbo.Incidents (IncidentID)
            ON DELETE CASCADE,
        CONSTRAINT FK_IncidentIndicators_Indicators FOREIGN KEY (IndicatorID)
            REFERENCES dbo.Indicators (IndicatorID)
            ON DELETE NO ACTION
    );
END
GO

/* ============================================================================
   10. dbo.Investigations
   ============================================================================ */
IF OBJECT_ID(N'dbo.Investigations', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Investigations (
        InvestigationID   INT IDENTITY(1,1) NOT NULL,
        InvestigationCode NVARCHAR(30)      NOT NULL,
        IncidentID        INT               NOT NULL,
        AssignedAnalystID INT               NOT NULL,
        Title             NVARCHAR(200)     NOT NULL,
        Status            NVARCHAR(30)      NOT NULL CONSTRAINT DF_Investigations_Status DEFAULT (N'Open'),
        Summary           NVARCHAR(MAX)     NULL,
        StartedAt         DATETIME2(0)      NOT NULL CONSTRAINT DF_Investigations_StartedAt DEFAULT (SYSUTCDATETIME()),
        CompletedAt       DATETIME2(0)      NULL,

        CONSTRAINT PK_Investigations PRIMARY KEY CLUSTERED (InvestigationID),
        CONSTRAINT UQ_Investigations_Code UNIQUE (InvestigationCode),
        CONSTRAINT FK_Investigations_Incidents FOREIGN KEY (IncidentID)
            REFERENCES dbo.Incidents (IncidentID)
            ON DELETE NO ACTION,
        CONSTRAINT FK_Investigations_Users FOREIGN KEY (AssignedAnalystID)
            REFERENCES dbo.Users (UserID)
            ON DELETE NO ACTION,
        CONSTRAINT CK_Investigations_Status CHECK (Status IN (N'Open', N'Active', N'Pending Review', N'Closed'))
    );
END
GO

/* ============================================================================
   11. dbo.InvestigationUpdates
   ============================================================================ */
IF OBJECT_ID(N'dbo.InvestigationUpdates', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.InvestigationUpdates (
        UpdateID        INT IDENTITY(1,1) NOT NULL,
        InvestigationID INT               NOT NULL,
        UpdatedByUserID INT               NOT NULL,
        UpdateNote      NVARCHAR(MAX)     NOT NULL,
        StatusAtUpdate  NVARCHAR(30)      NOT NULL,
        CreatedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_InvestigationUpdates_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_InvestigationUpdates PRIMARY KEY CLUSTERED (UpdateID),
        CONSTRAINT FK_InvestigationUpdates_Investigations FOREIGN KEY (InvestigationID)
            REFERENCES dbo.Investigations (InvestigationID)
            ON DELETE NO ACTION,
        CONSTRAINT FK_InvestigationUpdates_Users FOREIGN KEY (UpdatedByUserID)
            REFERENCES dbo.Users (UserID)
            ON DELETE NO ACTION,
        CONSTRAINT CK_InvestigationUpdates_Status CHECK (StatusAtUpdate IN (N'Open', N'Active', N'Pending Review', N'Closed'))
    );
END
GO

/* ============================================================================
   12. dbo.AuditLogs
   ============================================================================ */
IF OBJECT_ID(N'dbo.AuditLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AuditLogs (
        AuditLogID     INT IDENTITY(1,1) NOT NULL,
        UserID         INT               NOT NULL,
        ActionType     NVARCHAR(50)      NOT NULL,
        EntityName     NVARCHAR(60)      NOT NULL,
        EntityRecordID NVARCHAR(50)      NULL,
        Details        NVARCHAR(500)     NULL,
        CreatedAt      DATETIME2(0)      NOT NULL CONSTRAINT DF_AuditLogs_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_AuditLogs PRIMARY KEY CLUSTERED (AuditLogID),
        CONSTRAINT FK_AuditLogs_Users FOREIGN KEY (UserID)
            REFERENCES dbo.Users (UserID)
            ON DELETE NO ACTION
    );
END
GO

/* ============================================================================
   13. dbo.Notifications
   ============================================================================ */
IF OBJECT_ID(N'dbo.Notifications', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Notifications (
        NotificationID INT IDENTITY(1,1) NOT NULL,
        UserID         INT               NOT NULL,
        Title          NVARCHAR(150)     NOT NULL,
        Message        NVARCHAR(500)     NOT NULL,
        IsRead         BIT               NOT NULL CONSTRAINT DF_Notifications_IsRead DEFAULT (0),
        CreatedAt      DATETIME2(0)      NOT NULL CONSTRAINT DF_Notifications_CreatedAt DEFAULT (SYSUTCDATETIME()),

        CONSTRAINT PK_Notifications PRIMARY KEY CLUSTERED (NotificationID),
        CONSTRAINT FK_Notifications_Users FOREIGN KEY (UserID)
            REFERENCES dbo.Users (UserID)
            ON DELETE CASCADE
    );
END
GO

/* ============================================================================
   INDEXING STRATEGY (Non-Clustered & Filtered Indexes)
   ============================================================================ */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Users_RoleID' AND object_id = OBJECT_ID(N'dbo.Users'))
    CREATE NONCLUSTERED INDEX IX_Users_RoleID ON dbo.Users (RoleID);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Indicators_TypeStatusSeverity' AND object_id = OBJECT_ID(N'dbo.Indicators'))
    CREATE NONCLUSTERED INDEX IX_Indicators_TypeStatusSeverity ON dbo.Indicators (IndicatorTypeID, Status, Severity);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Incidents_StatusSeverityReportedAt' AND object_id = OBJECT_ID(N'dbo.Incidents'))
    CREATE NONCLUSTERED INDEX IX_Incidents_StatusSeverityReportedAt ON dbo.Incidents (Status, Severity, ReportedAt DESC);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Incidents_AssignedToUserID_Filtered' AND object_id = OBJECT_ID(N'dbo.Incidents'))
    CREATE NONCLUSTERED INDEX IX_Incidents_AssignedToUserID_Filtered ON dbo.Incidents (AssignedToUserID) WHERE AssignedToUserID IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ThreatReports_IndicatorID_Filtered' AND object_id = OBJECT_ID(N'dbo.ThreatReports'))
    CREATE NONCLUSTERED INDEX IX_ThreatReports_IndicatorID_Filtered ON dbo.ThreatReports (IndicatorID) WHERE IndicatorID IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Investigations_IncidentStatus' AND object_id = OBJECT_ID(N'dbo.Investigations'))
    CREATE NONCLUSTERED INDEX IX_Investigations_IncidentStatus ON dbo.Investigations (IncidentID, Status);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AuditLogs_UserCreatedAt' AND object_id = OBJECT_ID(N'dbo.AuditLogs'))
    CREATE NONCLUSTERED INDEX IX_AuditLogs_UserCreatedAt ON dbo.AuditLogs (UserID, CreatedAt DESC);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Notifications_UserReadCreatedAt' AND object_id = OBJECT_ID(N'dbo.Notifications'))
    CREATE NONCLUSTERED INDEX IX_Notifications_UserReadCreatedAt ON dbo.Notifications (UserID, IsRead, CreatedAt DESC);
GO

/* ============================================================================
   MINIMAL SAMPLE SEED DATA (Idempotent)
   ============================================================================ */
-- Seed Roles
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Admin')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Admin', N'Full system administration, user/role management, and audit oversight');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Analyst')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Analyst', N'Reviews IoCs/threat reports, manages incidents, and leads investigations');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Reporter')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Reporter', N'Submits threat reports, logs security incidents, and tracks own submissions');
GO

-- Seed IndicatorTypes
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'IP Address')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'IP Address', N'IPv4 or IPv6 network address');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'Domain')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'Domain', N'Fully qualified domain name (FQDN)');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'URL')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'URL', N'Uniform Resource Locator');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'File Hash')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'File Hash', N'MD5, SHA-1, or SHA-256 cryptographic hash');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'Email')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'Email', N'Suspicious sender or phishing email address');
GO

-- Seed Sample Users (Placeholder salted hashes for academic demo; replace via app registration)
DECLARE @AdminRoleID INT = (SELECT RoleID FROM dbo.Roles WHERE RoleName = N'Admin');
DECLARE @AnalystRoleID INT = (SELECT RoleID FROM dbo.Roles WHERE RoleName = N'Analyst');
DECLARE @ReporterRoleID INT = (SELECT RoleID FROM dbo.Roles WHERE RoleName = N'Reporter');

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'raffay.admin@threattrace.local')
    INSERT INTO dbo.Users (RoleID, FullName, Email, PasswordHash, Department)
    VALUES (@AdminRoleID, N'Raffay Sharjeel', N'raffay.admin@threattrace.local', N'$2b$10$SAMPLEHASHPLACEHOLDERADMIN00000000000000000000000000', N'Security Operations');

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'shadan.analyst@threattrace.local')
    INSERT INTO dbo.Users (RoleID, FullName, Email, PasswordHash, Department)
    VALUES (@AnalystRoleID, N'Khawaja Shadan Shakil', N'shadan.analyst@threattrace.local', N'$2b$10$SAMPLEHASHPLACEHOLDERANALYST000000000000000000000000', N'Threat Intelligence');

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = N'reporter.demo@threattrace.local')
    INSERT INTO dbo.Users (RoleID, FullName, Email, PasswordHash, Department)
    VALUES (@ReporterRoleID, N'Demo Reporter', N'reporter.demo@threattrace.local', N'$2b$10$SAMPLEHASHPLACEHOLDERREPORTER00000000000000000000000', N'IT Support');
GO

-- Seed Sample Assets
IF NOT EXISTS (SELECT 1 FROM dbo.Assets WHERE AssetCode = N'AST-SRV-001')
    INSERT INTO dbo.Assets (AssetCode, AssetName, AssetType, IPAddress, OwnerName, Criticality, Status)
    VALUES (N'AST-SRV-001', N'Primary Auth Gateway', N'Server', N'10.0.12.10', N'Infrastructure Team', N'Critical', N'Active');

IF NOT EXISTS (SELECT 1 FROM dbo.Assets WHERE AssetCode = N'AST-APP-002')
    INSERT INTO dbo.Assets (AssetCode, AssetName, AssetType, IPAddress, OwnerName, Criticality, Status)
    VALUES (N'AST-APP-002', N'ThreatTrace Web Portal', N'Application', N'10.0.14.25', N'AppSec Team', N'High', N'Active');
GO


SELECT DB_NAME() AS CurrentDatabase;
USE ThreatTraceDB;
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME IN ('Incidents', 'Roles', 'Users', 'Indicators');

USE ThreatTraceDB;
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
ORDER BY TABLE_NAME;

USE ThreatTraceDB;
SELECT TOP 5 * FROM dbo.Threats;


USE ThreatTraceDB;

INSERT INTO dbo.Threats (ThreatName, Category, Severity, Description)
VALUES (N'Connectivity Test', N'Test', N'Low', N'Temporary DB write check');

SELECT TOP 5 * FROM dbo.Threats ORDER BY ThreatID DESC;

DELETE FROM dbo.Threats WHERE ThreatName = N'Connectivity Test';

USE ThreatTraceDB;
SELECT TOP 5 * FROM dbo.Threats ORDER BY ThreatID DESC;

USE ThreatTraceDB;
SELECT TOP 5 * FROM dbo.Threats ORDER BY ThreatID DESC;

ALTER LOGIN sa ENABLE;
ALTER LOGIN sa WITH PASSWORD = 'ThreatTrace@123';


ALTER LOGIN sa ENABLE;
ALTER LOGIN sa WITH PASSWORD = 'ThreatTrace@123';

USE ThreatTraceDB;
SELECT TOP 5 * FROM dbo.Threats ORDER BY ThreatID DESC;


USE ThreatTraceDB;
SELECT TOP 5 * FROM dbo.Incidents ORDER BY IncidentID DESC;


