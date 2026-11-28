USE ProjectManagementDB;
GO

-- 1. Динамічна вибірка працівників за відділом, роллю та віковим діапазоном
CREATE PROCEDURE GetEmployeeData
    @DepartmentID INT = NULL,
    @Role NVARCHAR(50) = NULL,
    @MinAge INT = NULL,
    @MaxAge INT = NULL
AS
BEGIN
    SELECT 
        e.EmployeeID,
        e.FirstName,
        e.LastName,
        e.Role,
        d.Name AS DepartmentName,
        e.BirthDate
    FROM Employees e
    LEFT JOIN Departments d ON e.DepartmentID = d.DepartmentID
    WHERE
        (@DepartmentID IS NULL OR e.DepartmentID = @DepartmentID)
        AND (@Role IS NULL OR e.Role = @Role)
        AND (@MinAge IS NULL OR DATEDIFF(YEAR, e.BirthDate, GETDATE()) >= @MinAge)
        AND (@MaxAge IS NULL OR DATEDIFF(YEAR, e.BirthDate, GETDATE()) <= @MaxAge)
    ORDER BY d.Name, e.LastName, e.FirstName;
END;
GO

-- 2. Звіт щодо керівників усіх відділів компанії
CREATE PROCEDURE GetDepartmentHeads
AS
BEGIN
    SELECT 
        e.FirstName,
        e.LastName,
        d.Name AS DepartmentName
    FROM Employees e
    INNER JOIN Departments d ON e.EmployeeID = d.HeadID
    ORDER BY d.Name;
END;
GO

-- 3. Зведений список активних проєктів та договорів у заданому часовому діапазоні
CREATE PROCEDURE GetActiveProjectsAndContracts
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SELECT
        'Project' AS Type,
        p.ProjectID AS ItemID,
        p.Name AS ItemName,
        p.StartDate,
        p.EndDate
    FROM Projects p
    WHERE p.StartDate >= @StartDate AND p.EndDate <= @EndDate

    UNION ALL

    SELECT
        'Contract' AS Type,
        c.ContractID AS ItemID,
        c.Name AS ItemName,
        c.StartDate,
        c.EndDate
    FROM Contracts c
    WHERE c.StartDate >= @StartDate AND c.EndDate <= @EndDate;
END;
GO

-- 4. Деталізація зв'язків між договорами, проєктами та відповідальними менеджерами
CREATE PROCEDURE GetProjectsAndContractsInfo
    @ContractID INT = NULL,
    @ProjectID INT = NULL
AS
BEGIN
    IF @ContractID IS NOT NULL
    BEGIN
        SELECT
            c.ContractID,
            c.Name AS ContractName,
            c.StartDate AS ContractStartDate,
            c.EndDate AS ContractEndDate,
            p.ProjectID,
            p.Name AS ProjectName,
            p.StartDate AS ProjectStartDate,
            p.EndDate AS ProjectEndDate,
            e.FirstName + ' ' + e.LastName AS ManagerName
        FROM Contracts c
        INNER JOIN Projects p ON c.ContractID = p.ContractID
        INNER JOIN Employees e ON p.ManagerID = e.EmployeeID
        WHERE c.ContractID = @ContractID;
    END

    IF @ProjectID IS NOT NULL
    BEGIN
        SELECT
            p.ProjectID,
            p.Name AS ProjectName,
            p.StartDate AS ProjectStartDate,
            p.EndDate AS ProjectEndDate,
            c.ContractID,
            c.Name AS ContractName,
            c.StartDate AS ContractStartDate,
            c.EndDate AS ContractEndDate,
            e.FirstName + ' ' + e.LastName AS ManagerName
        FROM Projects p
        INNER JOIN Contracts c ON p.ContractID = c.ContractID
        INNER JOIN Employees e ON c.ManagerID = e.EmployeeID
        WHERE p.ProjectID = @ProjectID;
    END

    IF @ContractID IS NULL AND @ProjectID IS NULL
    BEGIN
        SELECT
            c.ContractID,
            c.Name AS ContractName,
            c.StartDate AS ContractStartDate,
            c.EndDate AS ContractEndDate,
            p.ProjectID,
            p.Name AS ProjectName,
            p.StartDate AS ProjectStartDate,
            p.EndDate AS ProjectEndDate,
            e.FirstName + ' ' + e.LastName AS ManagerName
        FROM Contracts c
        INNER JOIN Projects p ON c.ContractID = p.ContractID
        INNER JOIN Employees e ON p.ManagerID = e.EmployeeID;
    END
END;
GO

-- 5. Фінансовий звіт за вартістю завершених договорів та бюджетами проєктів за період
CREATE PROCEDURE GetCompletedContractsAndProjectsCost
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SELECT
        'Contract' AS Type,
        c.ContractID AS ItemID,
        c.Name AS ItemName,
        c.TotalCost AS Cost,
        c.StartDate,
        c.EndDate
    FROM Contracts c
    WHERE c.EndDate BETWEEN @StartDate AND @EndDate

    UNION ALL

    SELECT
        'Project' AS Type,
        p.ProjectID AS ItemID,
        p.Name AS ItemName,
        p.Budget AS Cost,
        p.StartDate,
        p.EndDate
    FROM Projects p
    WHERE p.EndDate BETWEEN @StartDate AND @EndDate;
END;
GO

-- 6. Історичний зріз розподілу та статусів обладнання на конкретну дату
CREATE PROCEDURE GetEquipmentDistribution
    @Date DATE = NULL
AS
BEGIN
    IF @Date IS NULL
    BEGIN
        SET @Date = GETDATE();
    END

    SELECT 
        e.EquipmentID,
        e.Name AS EquipmentName,
        eh.Status,
        d.Name AS DepartmentName,
        eh.CurrentDepartmentID,
        CASE 
            WHEN eh.Status = 'available' THEN 'Available for use'
            WHEN eh.Status = 'in use' THEN 'Currently in use'
            WHEN eh.Status = 'under repair' THEN 'Undergoing repair'
        END AS EquipmentStatus
    FROM Equipment e
    LEFT JOIN EquipmentHistory eh ON e.EquipmentID = eh.EquipmentID
    LEFT JOIN Departments d ON eh.CurrentDepartmentID = d.DepartmentID
    WHERE eh.ChangeDate <= @Date
    ORDER BY e.EquipmentID;
END;
GO

-- 7. Аналіз обладнання відділів, задіяних в реалізації конкретного проєкту
CREATE PROCEDURE GetEquipmentUsageByProject
    @ProjectID INT
AS
BEGIN
    SELECT 
        p.Name AS ProjectName,
        c.Name AS ContractName,
        e.Name AS EquipmentName
    FROM Projects p
    INNER JOIN Contracts c ON p.ContractID = c.ContractID
    INNER JOIN ProjectTeams pt ON p.ProjectID = pt.ProjectID
    INNER JOIN Employees emp ON pt.EmployeeID = emp.EmployeeID
    INNER JOIN Equipment e ON e.CurrentDepartmentID = emp.DepartmentID
    WHERE p.ProjectID = @ProjectID
    ORDER BY ProjectName, EquipmentName;
END;
GO

-- 8. Аналіз завантаженості працівників та їхніх ролей ві проєктах за період
CREATE PROCEDURE GetEmployeeProjectParticipation
    @EmployeeID INT = NULL,
    @Role VARCHAR(50) = NULL,
    @StartDate DATE = NULL,
    @EndDate DATE = NULL
AS
BEGIN
    IF @StartDate IS NULL
    BEGIN
        SET @StartDate = '1900-01-01';
    END

    IF @EndDate IS NULL
    BEGIN
        SET @EndDate = GETDATE();
    END

    SELECT 
        p.Name AS ProjectName,
        c.Name AS ContractName,
        p.StartDate AS ProjectStartDate,
        p.EndDate AS ProjectEndDate,
        pt.Role AS EmployeeRole,
        emp.FirstName + ' ' + emp.LastName AS EmployeeName
    FROM ProjectTeams pt
    INNER JOIN Projects p ON pt.ProjectID = p.ProjectID
    INNER JOIN Contracts c ON p.ContractID = c.ContractID
    INNER JOIN Employees emp ON pt.EmployeeID = emp.EmployeeID
    WHERE 
        (pt.EmployeeID = @EmployeeID OR @EmployeeID IS NULL)
        AND (pt.Role = @Role OR @Role IS NULL)
        AND (p.StartDate >= @StartDate AND p.EndDate <= @EndDate)
    ORDER BY ProjectName, EmployeeName;
END;
GO