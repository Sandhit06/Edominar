/*
================================================================================
  TECHNICAL TEST - DATABASE SCRIPT (SQL SERVER)
  Project      : ASP.NET Web Forms - User Registration & Management System
  Target DBMS  : Microsoft SQL Server 2016 / 2019 / 2022 (Express / Developer)
  Normalization: 3NF (States, Hobbies, Users, UserHobbies, ErrorLogs)
  Description  : Creates database, normalized tables, constraints, indexes,
                 master/sample seed data, and parameterized Stored Procedures
                 with structured TRY/CATCH transaction handling.
================================================================================
*/

--------------------------------------------------------------------------------
-- SECTION 1: DATABASE CREATION
--------------------------------------------------------------------------------
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'UserRegistrationTestDB')
BEGIN
    CREATE DATABASE [UserRegistrationTestDB];
END
GO

USE [UserRegistrationTestDB];
GO

--------------------------------------------------------------------------------
-- SECTION 2: TABLE DEFINITIONS (NORMALIZED 3NF SCHEMA)
--------------------------------------------------------------------------------

-- 2.1 Master Table: States (Bound to Auto-Complete Dropdown)
IF OBJECT_ID(N'dbo.States', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.States (
        StateId     INT IDENTITY(1,1) NOT NULL,
        StateName   NVARCHAR(100)     NOT NULL,
        StateCode   VARCHAR(10)       NOT NULL,
        IsActive    BIT               NOT NULL CONSTRAINT DF_States_IsActive DEFAULT (1),
        CONSTRAINT PK_States PRIMARY KEY CLUSTERED (StateId),
        CONSTRAINT UQ_States_StateName UNIQUE (StateName),
        CONSTRAINT UQ_States_StateCode UNIQUE (StateCode)
    );
END
GO

-- 2.2 Master Table: Hobbies (Bound to Multi-Select Dropdown)
IF OBJECT_ID(N'dbo.Hobbies', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Hobbies (
        HobbyId     INT IDENTITY(1,1) NOT NULL,
        HobbyName   NVARCHAR(100)     NOT NULL,
        IsActive    BIT               NOT NULL CONSTRAINT DF_Hobbies_IsActive DEFAULT (1),
        CONSTRAINT PK_Hobbies PRIMARY KEY CLUSTERED (HobbyId),
        CONSTRAINT UQ_Hobbies_HobbyName UNIQUE (HobbyName)
    );
END
GO

-- 2.3 Core Transaction Table: Users
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        UserId      INT IDENTITY(1,1) NOT NULL,
        FullName    NVARCHAR(150)     NOT NULL,
        EmailId     NVARCHAR(150)     NOT NULL,
        MobileNo    VARCHAR(15)       NOT NULL,
        Address     NVARCHAR(500)     NOT NULL,
        Gender      VARCHAR(20)       NOT NULL,
        StateId     INT               NOT NULL,
        IsActive    BIT               NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
        CreatedDate DATETIME2(0)      NOT NULL CONSTRAINT DF_Users_CreatedDate DEFAULT (SYSDATETIME()),
        UpdatedDate DATETIME2(0)      NULL,
        CONSTRAINT PK_Users PRIMARY KEY CLUSTERED (UserId),
        CONSTRAINT FK_Users_States FOREIGN KEY (StateId) REFERENCES dbo.States(StateId),
        CONSTRAINT UQ_Users_EmailId UNIQUE (EmailId),
        CONSTRAINT UQ_Users_MobileNo UNIQUE (MobileNo),
        CONSTRAINT CK_Users_Gender CHECK (Gender IN ('Male', 'Female', 'Other')),
        CONSTRAINT CK_Users_MobileNo CHECK (LEN(MobileNo) = 10 AND MobileNo NOT LIKE '%[^0-9]%')
    );

    CREATE NONCLUSTERED INDEX IX_Users_StateId ON dbo.Users (StateId);
    CREATE NONCLUSTERED INDEX IX_Users_CreatedDate ON dbo.Users (CreatedDate DESC);
END
GO

-- 2.4 Junction Table: UserHobbies (Many-to-Many Mapping for Multi-Select Hobbies)
IF OBJECT_ID(N'dbo.UserHobbies', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.UserHobbies (
        UserHobbyId INT IDENTITY(1,1) NOT NULL,
        UserId      INT               NOT NULL,
        HobbyId     INT               NOT NULL,
        CONSTRAINT PK_UserHobbies PRIMARY KEY CLUSTERED (UserHobbyId),
        CONSTRAINT FK_UserHobbies_Users FOREIGN KEY (UserId)
            REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
        CONSTRAINT FK_UserHobbies_Hobbies FOREIGN KEY (HobbyId)
            REFERENCES dbo.Hobbies(HobbyId),
        CONSTRAINT UQ_UserHobbies_User_Hobby UNIQUE (UserId, HobbyId)
    );

    CREATE NONCLUSTERED INDEX IX_UserHobbies_UserId ON dbo.UserHobbies (UserId);
END
GO

-- 2.5 Audit / Exception Logging Table: ErrorLogs
IF OBJECT_ID(N'dbo.ErrorLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ErrorLogs (
        ErrorLogId    INT IDENTITY(1,1) NOT NULL,
        ErrorSource   NVARCHAR(200)     NOT NULL,
        ErrorMessage  NVARCHAR(MAX)     NOT NULL,
        StackTrace    NVARCHAR(MAX)     NULL,
        RequestUrl    NVARCHAR(500)     NULL,
        LoggedDate    DATETIME2(0)      NOT NULL CONSTRAINT DF_ErrorLogs_LoggedDate DEFAULT (SYSDATETIME()),
        CONSTRAINT PK_ErrorLogs PRIMARY KEY CLUSTERED (ErrorLogId)
    );
END
GO

--------------------------------------------------------------------------------
-- SECTION 3: MASTER & SAMPLE SEED DATA
--------------------------------------------------------------------------------

-- 3.1 Seed Indian States & Union Territories
IF NOT EXISTS (SELECT 1 FROM dbo.States)
BEGIN
    INSERT INTO dbo.States (StateName, StateCode) VALUES
    (N'Andhra Pradesh', 'AP'),
    (N'Arunachal Pradesh', 'AR'),
    (N'Assam', 'AS'),
    (N'Bihar', 'BR'),
    (N'Chhattisgarh', 'CG'),
    (N'Goa', 'GA'),
    (N'Gujarat', 'GJ'),
    (N'Haryana', 'HR'),
    (N'Himachal Pradesh', 'HP'),
    (N'Jharkhand', 'JH'),
    (N'Karnataka', 'KA'),
    (N'Kerala', 'KL'),
    (N'Madhya Pradesh', 'MP'),
    (N'Maharashtra', 'MH'),
    (N'Manipur', 'MN'),
    (N'Meghalaya', 'ML'),
    (N'Mizoram', 'MZ'),
    (N'Nagaland', 'NL'),
    (N'Odisha', 'OD'),
    (N'Punjab', 'PB'),
    (N'Rajasthan', 'RJ'),
    (N'Sikkim', 'SK'),
    (N'Tamil Nadu', 'TN'),
    (N'Telangana', 'TS'),
    (N'Tripura', 'TR'),
    (N'Uttar Pradesh', 'UP'),
    (N'Uttarakhand', 'UK'),
    (N'West Bengal', 'WB'),
    (N'Andaman and Nicobar Islands', 'AN'),
    (N'Chandigarh', 'CH'),
    (N'Dadra and Nagar Haveli and Daman and Diu', 'DN'),
    (N'Delhi (NCT)', 'DL'),
    (N'Jammu and Kashmir', 'JK'),
    (N'Ladakh', 'LA'),
    (N'Lakshadweep', 'LD'),
    (N'Puducherry', 'PY');
END
GO

-- 3.2 Seed Hobbies Master Data
IF NOT EXISTS (SELECT 1 FROM dbo.Hobbies)
BEGIN
    INSERT INTO dbo.Hobbies (HobbyName) VALUES
    (N'Reading'),
    (N'Coding & Technology'),
    (N'Music'),
    (N'Travelling'),
    (N'Photography'),
    (N'Cricket'),
    (N'Badminton'),
    (N'Cooking'),
    (N'Gaming'),
    (N'Fitness & Yoga'),
    (N'Painting & Design'),
    (N'Gardening');
END
GO

-- 3.3 Seed Sample Users (So GridView renders realistic records immediately)
IF NOT EXISTS (SELECT 1 FROM dbo.Users)
BEGIN
    DECLARE @TN INT = (SELECT StateId FROM dbo.States WHERE StateCode = 'TN');
    DECLARE @KA INT = (SELECT StateId FROM dbo.States WHERE StateCode = 'KA');
    DECLARE @MH INT = (SELECT StateId FROM dbo.States WHERE StateCode = 'MH');

    INSERT INTO dbo.Users (FullName, EmailId, MobileNo, Address, Gender, StateId)
    VALUES
    (N'Ananya Subramanian', N'ananya.s@example.com', '9840123456', N'14 Cathedral Road, Gopalapuram, Chennai - 600086', 'Female', @TN),
    (N'Rohan Deshmukh',     N'rohan.d@example.com',  '9820456789', N'Flat 402, Baner Road, Pune - 411045', 'Male', @MH),
    (N'Karthik Nair',       N'karthik.n@example.com','9900789123', N'22 Indiranagar 100 Feet Road, Bengaluru - 560038', 'Male', @KA);

    -- Link Sample Hobbies
    INSERT INTO dbo.UserHobbies (UserId, HobbyId)
    SELECT u.UserId, h.HobbyId
    FROM dbo.Users u
    CROSS JOIN dbo.Hobbies h
    WHERE (u.EmailId = N'ananya.s@example.com' AND h.HobbyName IN (N'Reading', N'Music', N'Photography'))
       OR (u.EmailId = N'rohan.d@example.com'  AND h.HobbyName IN (N'Coding & Technology', N'Travelling', N'Cricket'))
       OR (u.EmailId = N'karthik.n@example.com' AND h.HobbyName IN (N'Fitness & Yoga', N'Badminton', N'Cooking'));
END
GO

--------------------------------------------------------------------------------
-- SECTION 4: STORED PROCEDURES (CRUD, MASTER LOOKUPS & ERROR LOGGING)
--------------------------------------------------------------------------------

-- 4.1 Get All Active States (for Auto-Complete Dropdown)
CREATE OR ALTER PROCEDURE dbo.sp_GetAllStates
AS
BEGIN
    SET NOCOUNT ON;
    SELECT StateId, StateName, StateCode
    FROM dbo.States
    WHERE IsActive = 1
    ORDER BY StateName ASC;
END
GO

-- 4.2 Get All Active Hobbies (for Multi-Select Dropdown)
CREATE OR ALTER PROCEDURE dbo.sp_GetAllHobbies
AS
BEGIN
    SET NOCOUNT ON;
    SELECT HobbyId, HobbyName
    FROM dbo.Hobbies
    WHERE IsActive = 1
    ORDER BY HobbyName ASC;
END
GO

-- 4.3 Get All Users with State Name & Comma-Separated Hobbies (for GridView)
CREATE OR ALTER PROCEDURE dbo.sp_GetAllUsers
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.UserId,
        u.FullName,
        u.EmailId,
        u.MobileNo,
        u.Address,
        u.Gender,
        u.StateId,
        s.StateName,
        ISNULL(STUFF((
            SELECT ', ' + h.HobbyName
            FROM dbo.UserHobbies uh
            INNER JOIN dbo.Hobbies h ON uh.HobbyId = h.HobbyId
            WHERE uh.UserId = u.UserId
            ORDER BY h.HobbyName
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''), '') AS Hobbies,
        ISNULL(STUFF((
            SELECT ',' + CAST(uh.HobbyId AS VARCHAR(10))
            FROM dbo.UserHobbies uh
            WHERE uh.UserId = u.UserId
            ORDER BY uh.HobbyId
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '') AS HobbyIds,
        u.CreatedDate,
        u.UpdatedDate
    FROM dbo.Users u
    INNER JOIN dbo.States s ON u.StateId = s.StateId
    WHERE u.IsActive = 1
    ORDER BY u.UserId DESC;
END
GO

-- 4.4 Get Single User By ID (for Edit & Detail Modal)
CREATE OR ALTER PROCEDURE dbo.sp_GetUserById
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.UserId,
        u.FullName,
        u.EmailId,
        u.MobileNo,
        u.Address,
        u.Gender,
        u.StateId,
        s.StateName,
        ISNULL(STUFF((
            SELECT ', ' + h.HobbyName
            FROM dbo.UserHobbies uh
            INNER JOIN dbo.Hobbies h ON uh.HobbyId = h.HobbyId
            WHERE uh.UserId = u.UserId
            ORDER BY h.HobbyName
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''), '') AS Hobbies,
        ISNULL(STUFF((
            SELECT ',' + CAST(uh.HobbyId AS VARCHAR(10))
            FROM dbo.UserHobbies uh
            WHERE uh.UserId = u.UserId
            ORDER BY uh.HobbyId
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '') AS HobbyIds,
        u.CreatedDate,
        u.UpdatedDate
    FROM dbo.Users u
    INNER JOIN dbo.States s ON u.StateId = s.StateId
    WHERE u.UserId = @UserId AND u.IsActive = 1;
END
GO

-- 4.5 Insert New User + Multi-Select Hobbies (Transactional)
CREATE OR ALTER PROCEDURE dbo.sp_InsertUser
    @FullName   NVARCHAR(150),
    @EmailId    NVARCHAR(150),
    @MobileNo   VARCHAR(15),
    @Address    NVARCHAR(500),
    @Gender     VARCHAR(20),
    @StateId    INT,
    @HobbyIds   NVARCHAR(500), -- Comma-separated HobbyIds e.g. '1,3,5'
    @NewUserId  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Users (FullName, EmailId, MobileNo, Address, Gender, StateId)
        VALUES (LTRIM(RTRIM(@FullName)), LOWER(LTRIM(RTRIM(@EmailId))), LTRIM(RTRIM(@MobileNo)),
                LTRIM(RTRIM(@Address)), @Gender, @StateId);

        SET @NewUserId = SCOPE_IDENTITY();

        -- Parse comma-separated HobbyIds using XML (compatible with SQL Server 2012+)
        IF NULLIF(LTRIM(RTRIM(@HobbyIds)), '') IS NOT NULL
        BEGIN
            DECLARE @Xml XML = CAST('<r>' + REPLACE(@HobbyIds, ',', '</r><r>') + '</r>' AS XML);

            INSERT INTO dbo.UserHobbies (UserId, HobbyId)
            SELECT DISTINCT @NewUserId, CAST(T.c.value('.', 'NVARCHAR(20)') AS INT)
            FROM @Xml.nodes('/r') AS T(c)
            WHERE LTRIM(RTRIM(T.c.value('.', 'NVARCHAR(20)'))) <> '';
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 4.6 Update Existing User + Replace Multi-Select Hobbies (Transactional)
CREATE OR ALTER PROCEDURE dbo.sp_UpdateUser
    @UserId     INT,
    @FullName   NVARCHAR(150),
    @EmailId    NVARCHAR(150),
    @MobileNo   VARCHAR(15),
    @Address    NVARCHAR(500),
    @Gender     VARCHAR(20),
    @StateId    INT,
    @HobbyIds   NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE dbo.Users
        SET FullName    = LTRIM(RTRIM(@FullName)),
            EmailId     = LOWER(LTRIM(RTRIM(@EmailId))),
            MobileNo    = LTRIM(RTRIM(@MobileNo)),
            Address     = LTRIM(RTRIM(@Address)),
            Gender      = @Gender,
            StateId     = @StateId,
            UpdatedDate = SYSDATETIME()
        WHERE UserId = @UserId AND IsActive = 1;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('User record not found or already deleted.', 16, 1);
        END

        DELETE FROM dbo.UserHobbies WHERE UserId = @UserId;

        IF NULLIF(LTRIM(RTRIM(@HobbyIds)), '') IS NOT NULL
        BEGIN
            DECLARE @Xml XML = CAST('<r>' + REPLACE(@HobbyIds, ',', '</r><r>') + '</r>' AS XML);

            INSERT INTO dbo.UserHobbies (UserId, HobbyId)
            SELECT DISTINCT @UserId, CAST(T.c.value('.', 'NVARCHAR(20)') AS INT)
            FROM @Xml.nodes('/r') AS T(c)
            WHERE LTRIM(RTRIM(T.c.value('.', 'NVARCHAR(20)'))) <> '';
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 4.7 Delete User (Hard Delete with Cascading UserHobbies Cleanup)
CREATE OR ALTER PROCEDURE dbo.sp_DeleteUser
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM dbo.Users WHERE UserId = @UserId;

        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR('User record not found.', 16, 1);
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 4.8 Log Application Exceptions to Database
CREATE OR ALTER PROCEDURE dbo.sp_LogError
    @ErrorSource   NVARCHAR(200),
    @ErrorMessage  NVARCHAR(MAX),
    @StackTrace    NVARCHAR(MAX) = NULL,
    @RequestUrl    NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.ErrorLogs (ErrorSource, ErrorMessage, StackTrace, RequestUrl)
    VALUES (@ErrorSource, @ErrorMessage, @StackTrace, @RequestUrl);
END
GO

--------------------------------------------------------------------------------
-- SECTION 5: VERIFICATION QUERIES
--------------------------------------------------------------------------------
-- Verify master counts & sample user join:
SELECT COUNT(*) AS TotalStates  FROM dbo.States;
SELECT COUNT(*) AS TotalHobbies FROM dbo.Hobbies;
EXEC dbo.sp_GetAllUsers;
GO
