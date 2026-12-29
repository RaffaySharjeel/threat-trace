USE ThreatTraceDB;
GO

/* ============================================================
   1. Add missing columns to existing tables (idempotent)
   ============================================================ */

-- dbo.Assets
IF COL_LENGTH('dbo.Assets', 'AssetCode') IS NULL
    ALTER TABLE dbo.Assets ADD AssetCode NVARCHAR(30) NULL;
IF COL_LENGTH('dbo.Assets', 'OwnerName') IS NULL
    ALTER TABLE dbo.Assets ADD OwnerName NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Assets', 'Criticality') IS NULL
    ALTER TABLE dbo.Assets ADD Criticality NVARCHAR(20) NOT NULL CONSTRAINT DF_Assets_Criticality DEFAULT N'Medium';
IF COL_LENGTH('dbo.Assets', 'Status') IS NULL
    ALTER TABLE dbo.Assets ADD Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Assets_Status DEFAULT N'Active';
GO

-- dbo.Users
IF COL_LENGTH('dbo.Users', 'RoleID') IS NULL
    ALTER TABLE dbo.Users ADD RoleID INT NULL;
IF COL_LENGTH('dbo.Users', 'IsActive') IS NULL
    ALTER TABLE dbo.Users ADD IsActive BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT 1;
IF COL_LENGTH('dbo.Users', 'LastLoginAt') IS NULL
    ALTER TABLE dbo.Users ADD LastLoginAt DATETIME2 NULL;
IF COL_LENGTH('dbo.Users', 'Department') IS NULL
    ALTER TABLE dbo.Users ADD Department NVARCHAR(100) NULL;
GO

-- dbo.Investigations
IF COL_LENGTH('dbo.Investigations', 'IncidentID') IS NULL
    ALTER TABLE dbo.Investigations ADD IncidentID INT NULL;
IF COL_LENGTH('dbo.Investigations', 'LeadAnalystID') IS NULL
    ALTER TABLE dbo.Investigations ADD LeadAnalystID INT NULL;
IF COL_LENGTH('dbo.Investigations', 'Summary') IS NULL
    ALTER TABLE dbo.Investigations ADD Summary NVARCHAR(MAX) NULL;
IF COL_LENGTH('dbo.Investigations', 'ClosedAt') IS NULL
    ALTER TABLE dbo.Investigations ADD ClosedAt DATETIME2 NULL;
IF COL_LENGTH('dbo.Investigations', 'CompletedAt') IS NULL
    ALTER TABLE dbo.Investigations ADD CompletedAt DATETIME2 NULL;
IF COL_LENGTH('dbo.Investigations', 'Title') IS NULL
    ALTER TABLE dbo.Investigations ADD Title NVARCHAR(200) NULL;
IF COL_LENGTH('dbo.Investigations', 'InvestigationCode') IS NULL
    ALTER TABLE dbo.Investigations ADD InvestigationCode NVARCHAR(30) NULL;
IF COL_LENGTH('dbo.Investigations', 'CreatedAt') IS NULL
    ALTER TABLE dbo.Investigations ADD CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Investigations_CreatedAt DEFAULT SYSUTCDATETIME();
GO

/* ============================================================
   2. Create missing tables from ThreatTraceDB_schema.sql
   ============================================================ */

IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles (
        RoleID      INT IDENTITY(1,1) PRIMARY KEY,
        RoleName    NVARCHAR(50)  NOT NULL UNIQUE,
        Description NVARCHAR(255) NULL,
        CreatedAt   DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
IF COL_LENGTH('dbo.AuditLogs', 'EntityRecordID') IS NULL
    ALTER TABLE dbo.AuditLogs ADD EntityRecordID NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.AuditLogs', 'EntityName') IS NULL
    ALTER TABLE dbo.AuditLogs ADD EntityName NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.AuditLogs', 'ActionType') IS NULL
    ALTER TABLE dbo.AuditLogs ADD ActionType NVARCHAR(100) NULL;
GO

IF OBJECT_ID(N'dbo.IndicatorTypes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IndicatorTypes (
        IndicatorTypeID INT IDENTITY(1,1) PRIMARY KEY,
        TypeName        NVARCHAR(50)  NOT NULL UNIQUE,
        Description     NVARCHAR(255) NULL
    );
END
GO

IF OBJECT_ID(N'dbo.Indicators', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Indicators (
        IndicatorID     INT IDENTITY(1,1) PRIMARY KEY,
        IndicatorTypeID INT           NOT NULL,
        IndicatorValue  NVARCHAR(500) NOT NULL,
        Severity        NVARCHAR(20)  NOT NULL DEFAULT N'Medium',
        ConfidenceScore INT           NOT NULL DEFAULT 50,
        Source          NVARCHAR(150) NULL,
        Status          NVARCHAR(20)  NOT NULL DEFAULT N'Active',
        FirstSeenAt     DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        LastSeenAt      DATETIME2     NULL,
        CreatedByUserID INT           NULL,
        CreatedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_Indicators_Type FOREIGN KEY (IndicatorTypeID) REFERENCES dbo.IndicatorTypes(IndicatorTypeID)
    );
END
GO

IF OBJECT_ID(N'dbo.Incidents', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Incidents (
        IncidentID      INT IDENTITY(1,1) PRIMARY KEY,
        IncidentCode    NVARCHAR(30)  NOT NULL UNIQUE,
        Title           NVARCHAR(200) NOT NULL,
        Description     NVARCHAR(MAX) NULL,
        Severity        NVARCHAR(20)  NOT NULL DEFAULT N'Medium',
        Status          NVARCHAR(30)  NOT NULL DEFAULT N'Open',
        DetectedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        ReportedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        ResolvedAt      DATETIME2     NULL,
        ReportedByUserID INT          NULL,
        AssignedToUserID INT          NULL,
        CreatedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        UpdatedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
IF COL_LENGTH('dbo.Incidents', 'ReportedAt') IS NULL
    ALTER TABLE dbo.Incidents ADD ReportedAt DATETIME2 NOT NULL CONSTRAINT DF_Incidents_ReportedAt DEFAULT SYSUTCDATETIME();
IF COL_LENGTH('dbo.Incidents', 'Category') IS NULL
    ALTER TABLE dbo.Incidents ADD Category NVARCHAR(50) NOT NULL CONSTRAINT DF_Incidents_Category DEFAULT N'General';
IF COL_LENGTH('dbo.Incidents', 'CreatedByUserID') IS NULL
    ALTER TABLE dbo.Incidents ADD CreatedByUserID INT NULL;
GO

IF OBJECT_ID(N'dbo.IncidentAssets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IncidentAssets (
        IncidentID INT NOT NULL,
        AssetID    INT NOT NULL,
        ImpactNote NVARCHAR(255) NULL,
        LinkedAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_IncidentAssets PRIMARY KEY (IncidentID, AssetID),
        CONSTRAINT FK_IncidentAssets_Incident FOREIGN KEY (IncidentID) REFERENCES dbo.Incidents(IncidentID) ON DELETE CASCADE,
        CONSTRAINT FK_IncidentAssets_Asset FOREIGN KEY (AssetID) REFERENCES dbo.Assets(AssetID) ON DELETE CASCADE
    );
END
GO

IF OBJECT_ID(N'dbo.IncidentIndicators', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IncidentIndicators (
        IncidentID  INT NOT NULL,
        IndicatorID INT NOT NULL,
        MatchedAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_IncidentIndicators PRIMARY KEY (IncidentID, IndicatorID),
        CONSTRAINT FK_IncidentIndicators_Incident FOREIGN KEY (IncidentID) REFERENCES dbo.Incidents(IncidentID) ON DELETE CASCADE,
        CONSTRAINT FK_IncidentIndicators_Indicator FOREIGN KEY (IndicatorID) REFERENCES dbo.Indicators(IndicatorID) ON DELETE CASCADE
    );
END
GO

IF OBJECT_ID(N'dbo.InvestigationUpdates', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.InvestigationUpdates (
        UpdateID        INT IDENTITY(1,1) PRIMARY KEY,
        InvestigationID INT           NOT NULL,
        AuthorUserID    INT           NULL,
        Note            NVARCHAR(MAX) NOT NULL,
        CreatedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_InvestigationUpdates_Investigation FOREIGN KEY (InvestigationID) REFERENCES dbo.Investigations(InvestigationID) ON DELETE CASCADE
    );
END
GO

IF OBJECT_ID(N'dbo.AuditLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AuditLogs (
        AuditLogID  BIGINT IDENTITY(1,1) PRIMARY KEY,
        UserID      INT           NULL,
        Action      NVARCHAR(100) NOT NULL,
        EntityType  NVARCHAR(50)  NOT NULL,
        EntityID    NVARCHAR(50)  NULL,
        EntityRecordID NVARCHAR(50) NULL,
        Details     NVARCHAR(MAX) NULL,
        IPAddress   NVARCHAR(45)  NULL,
        CreatedAt   DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
IF COL_LENGTH('dbo.AuditLogs', 'EntityRecordID') IS NULL
    ALTER TABLE dbo.AuditLogs ADD EntityRecordID NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.AuditLogs', 'EntityName') IS NULL
    ALTER TABLE dbo.AuditLogs ADD EntityName NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.AuditLogs', 'ActionType') IS NULL
    ALTER TABLE dbo.AuditLogs ADD ActionType NVARCHAR(100) NULL;
GO

IF OBJECT_ID(N'dbo.Notifications', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Notifications (
        NotificationID INT IDENTITY(1,1) PRIMARY KEY,
        UserID         INT           NOT NULL,
        Title          NVARCHAR(150) NOT NULL,
        Message        NVARCHAR(500) NOT NULL,
        IsRead         BIT           NOT NULL DEFAULT 0,
        CreatedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* ============================================================
   3. Seed minimum required lookup rows (idempotent)
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Admin')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Admin', N'Full system administrator');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Analyst')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Analyst', N'SOC security analyst');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Reporter')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Reporter', N'Incident reporter / read-only');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'IP Address')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'IP Address', N'IPv4 or IPv6 address');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'Domain')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'Domain', N'Malicious domain name');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'URL')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'URL', N'Malicious URL');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'File Hash')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'File Hash', N'MD5, SHA1, or SHA256 hash');
IF NOT EXISTS (SELECT 1 FROM dbo.IndicatorTypes WHERE TypeName = N'Email')
    INSERT INTO dbo.IndicatorTypes (TypeName, Description) VALUES (N'Email', N'Phishing or malicious email address');
GO
