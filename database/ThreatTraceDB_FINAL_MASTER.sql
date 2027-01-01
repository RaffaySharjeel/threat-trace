/* ============================================================================
   ThreatTraceDB — FINAL MASTER SCHEMA & SEED SCRIPT
   Compatible with: SQL Server 2022 (Local SSMS) & MonsterASP.NET (Cloud MSSQL)

   INSTRUCTIONS:
   - Local SSMS: Create database `ThreatTraceDB` first if it does not exist,
     then select `ThreatTraceDB` in the SSMS database dropdown (or uncomment
     `USE ThreatTraceDB;` below) before executing.
   - MonsterASP.NET / Shared Cloud SQL: Select your pre-created database in
     SSMS Object Explorer and execute this script directly (do NOT run
     CREATE DATABASE on shared hosting).
   ============================================================================ */

-- USE ThreatTraceDB;
-- GO

/* 1. Roles */
IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles (
        RoleID      INT IDENTITY(1,1) PRIMARY KEY,
        RoleName    NVARCHAR(50)  NOT NULL UNIQUE,
        Description NVARCHAR(255) NULL,
        CreatedAt   DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* 2. Users */
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        UserID       INT IDENTITY(1,1) PRIMARY KEY,
        FullName     NVARCHAR(100) NOT NULL,
        Email        NVARCHAR(150) NOT NULL UNIQUE,
        PasswordHash NVARCHAR(500) NOT NULL,
        Role         NVARCHAR(50)  NULL,
        RoleID       INT           NULL,
        Department   NVARCHAR(100) NULL,
        IsActive     BIT           NOT NULL DEFAULT 1,
        LastLoginAt  DATETIME2     NULL,
        CreatedAt    DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_Users_Roles FOREIGN KEY (RoleID) REFERENCES dbo.Roles(RoleID)
    );
END
IF COL_LENGTH('dbo.Users', 'RoleID') IS NULL
    ALTER TABLE dbo.Users ADD RoleID INT NULL;
IF COL_LENGTH('dbo.Users', 'Department') IS NULL
    ALTER TABLE dbo.Users ADD Department NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Users', 'IsActive') IS NULL
    ALTER TABLE dbo.Users ADD IsActive BIT NOT NULL CONSTRAINT DF_Users_IsActive_Master DEFAULT 1;
IF COL_LENGTH('dbo.Users', 'LastLoginAt') IS NULL
    ALTER TABLE dbo.Users ADD LastLoginAt DATETIME2 NULL;
GO

/* 3. Threats */
IF OBJECT_ID(N'dbo.Threats', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Threats (
        ThreatID    INT IDENTITY(1,1) PRIMARY KEY,
        ThreatName  NVARCHAR(200) NOT NULL,
        Category    NVARCHAR(100) NOT NULL DEFAULT N'IP Address',
        Severity    NVARCHAR(20)  NOT NULL DEFAULT N'Medium',
        Description NVARCHAR(MAX) NULL,
        CreatedAt   DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* 4. IndicatorTypes */
IF OBJECT_ID(N'dbo.IndicatorTypes', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IndicatorTypes (
        IndicatorTypeID INT IDENTITY(1,1) PRIMARY KEY,
        TypeName        NVARCHAR(50)  NOT NULL UNIQUE,
        Description     NVARCHAR(255) NULL
    );
END
GO

/* 5. Indicators */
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
        CONSTRAINT FK_Indicators_Type_Master FOREIGN KEY (IndicatorTypeID) REFERENCES dbo.IndicatorTypes(IndicatorTypeID)
    );
END
GO

/* 6. Assets */
IF OBJECT_ID(N'dbo.Assets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Assets (
        AssetID     INT IDENTITY(1,1) PRIMARY KEY,
        AssetCode   NVARCHAR(30)  NULL,
        AssetName   NVARCHAR(150) NOT NULL,
        AssetType   NVARCHAR(50)  NOT NULL DEFAULT N'Server',
        IPAddress   NVARCHAR(45)  NULL,
        OwnerUserID INT           NULL,
        OwnerName   NVARCHAR(100) NULL,
        Criticality NVARCHAR(20)  NOT NULL DEFAULT N'Medium',
        Status      NVARCHAR(20)  NOT NULL DEFAULT N'Active',
        CreatedAt   DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
IF COL_LENGTH('dbo.Assets', 'AssetCode') IS NULL
    ALTER TABLE dbo.Assets ADD AssetCode NVARCHAR(30) NULL;
IF COL_LENGTH('dbo.Assets', 'OwnerName') IS NULL
    ALTER TABLE dbo.Assets ADD OwnerName NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Assets', 'Criticality') IS NULL
    ALTER TABLE dbo.Assets ADD Criticality NVARCHAR(20) NOT NULL CONSTRAINT DF_Assets_Crit_Master DEFAULT N'Medium';
IF COL_LENGTH('dbo.Assets', 'Status') IS NULL
    ALTER TABLE dbo.Assets ADD Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Assets_Status_Master DEFAULT N'Active';
GO

/* 7. Incidents */
IF OBJECT_ID(N'dbo.Incidents', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Incidents (
        IncidentID       INT IDENTITY(1,1) PRIMARY KEY,
        IncidentCode     NVARCHAR(30)  NOT NULL UNIQUE,
        Title            NVARCHAR(200) NOT NULL,
        Category         NVARCHAR(50)  NOT NULL DEFAULT N'General',
        Description      NVARCHAR(MAX) NULL,
        Severity         NVARCHAR(20)  NOT NULL DEFAULT N'Medium',
        Status           NVARCHAR(30)  NOT NULL DEFAULT N'Open',
        DetectedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        ReportedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        ResolvedAt       DATETIME2     NULL,
        ReportedByUserID INT           NULL,
        AssignedToUserID INT           NULL,
        CreatedByUserID  INT           NULL,
        CreatedAt        DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        UpdatedAt        DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* 8. IncidentAssets */
IF OBJECT_ID(N'dbo.IncidentAssets', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IncidentAssets (
        IncidentID INT NOT NULL,
        AssetID    INT NOT NULL,
        ImpactNote NVARCHAR(255) NULL,
        LinkedAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_IncidentAssets_Master PRIMARY KEY (IncidentID, AssetID),
        CONSTRAINT FK_IncidentAssets_Inc_Master FOREIGN KEY (IncidentID) REFERENCES dbo.Incidents(IncidentID) ON DELETE CASCADE,
        CONSTRAINT FK_IncidentAssets_Ast_Master FOREIGN KEY (AssetID) REFERENCES dbo.Assets(AssetID) ON DELETE CASCADE
    );
END
GO

/* 9. IncidentIndicators */
IF OBJECT_ID(N'dbo.IncidentIndicators', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IncidentIndicators (
        IncidentID  INT NOT NULL,
        IndicatorID INT NOT NULL,
        MatchedAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_IncidentIndicators_Master PRIMARY KEY (IncidentID, IndicatorID),
        CONSTRAINT FK_IncidentIndicators_Inc_Master FOREIGN KEY (IncidentID) REFERENCES dbo.Incidents(IncidentID) ON DELETE CASCADE,
        CONSTRAINT FK_IncidentIndicators_Ind_Master FOREIGN KEY (IndicatorID) REFERENCES dbo.Indicators(IndicatorID) ON DELETE CASCADE
    );
END
GO

/* 10. ThreatReports */
IF OBJECT_ID(N'dbo.ThreatReports', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ThreatReports (
        ReportID   INT IDENTITY(1,1) PRIMARY KEY,
        Title      NVARCHAR(200) NOT NULL,
        Details    NVARCHAR(MAX) NULL,
        SourceIP   NVARCHAR(45)  NULL,
        SourceURL  NVARCHAR(500) NULL,
        Status     NVARCHAR(30)  NOT NULL DEFAULT N'Open',
        ThreatID   INT           NULL,
        AssetID    INT           NULL,
        ReportedBy INT           NULL,
        ReportedAt DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* 11. Investigations */
IF OBJECT_ID(N'dbo.Investigations', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Investigations (
        InvestigationID   INT IDENTITY(1,1) PRIMARY KEY,
        InvestigationCode NVARCHAR(30)  NULL,
        IncidentID        INT           NULL,
        ReportID          INT           NULL,
        AssignedAnalystID INT           NULL,
        LeadAnalystID     INT           NULL,
        Title             NVARCHAR(200) NULL,
        Findings          NVARCHAR(MAX) NULL,
        Summary           NVARCHAR(MAX) NULL,
        Status            NVARCHAR(30)  NOT NULL DEFAULT N'Open',
        StartedAt         DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        ResolvedAt        DATETIME2     NULL,
        ClosedAt          DATETIME2     NULL,
        CompletedAt       DATETIME2     NULL,
        CreatedAt         DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* 12. InvestigationUpdates */
IF OBJECT_ID(N'dbo.InvestigationUpdates', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.InvestigationUpdates (
        UpdateID        INT IDENTITY(1,1) PRIMARY KEY,
        InvestigationID INT           NOT NULL,
        AuthorUserID    INT           NULL,
        Note            NVARCHAR(MAX) NOT NULL,
        CreatedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT FK_InvUpdates_Inv_Master FOREIGN KEY (InvestigationID) REFERENCES dbo.Investigations(InvestigationID) ON DELETE CASCADE
    );
END
GO

/* 13. AuditLogs */
IF OBJECT_ID(N'dbo.AuditLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AuditLogs (
        AuditLogID     BIGINT IDENTITY(1,1) PRIMARY KEY,
        UserID         INT           NULL,
        Action         NVARCHAR(100) NOT NULL,
        ActionType     NVARCHAR(100) NULL,
        EntityType     NVARCHAR(50)  NOT NULL,
        EntityID       NVARCHAR(50)  NULL,
        EntityRecordID NVARCHAR(50)  NULL,
        EntityName     NVARCHAR(100) NULL,
        Details        NVARCHAR(MAX) NULL,
        IPAddress      NVARCHAR(45)  NULL,
        CreatedAt      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

/* 14. Notifications */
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

/* ============================================================================
   Seed Lookup Data (Idempotent)
   Register real users via /register so passwords are salted & hashed with scrypt.
   ============================================================================ */
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Admin')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Admin', N'Full system administrator');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Analyst')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Analyst', N'SOC security analyst');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Reporter')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Reporter', N'Incident reporter');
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
