-- Створення та вибір бази даних
-- CREATE DATABASE ProjectManagementDB;
-- GO
USE ProjectManagementDB;
GO

-- 1. Таблиця працівників
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Role NVARCHAR(50) NOT NULL,
    DepartmentID INT NULL,
    NumOfPatents INT NULL,
    EquipmentManaged NVARCHAR(100) NULL,
    Position NVARCHAR(50) NOT NULL,
    BirthDate DATE NULL
);

-- 2. Таблиця відділів
CREATE TABLE Departments (
    DepartmentID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    HeadID INT,
    FOREIGN KEY (HeadID) REFERENCES Employees(EmployeeID)
);

-- 3. Таблиця договорів
CREATE TABLE Contracts (
    ContractID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    TotalCost DECIMAL(18, 2) NOT NULL CHECK (TotalCost >= 0),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    ManagerID INT,
    FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID),
    CONSTRAINT chk_Dates CHECK (StartDate < EndDate)
);

-- 4. Таблиця проєктів
CREATE TABLE Projects (
    ProjectID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Budget DECIMAL(18, 2) NOT NULL CHECK (Budget > 0),
    DepartmentID INT NOT NULL,
    ContractID INT NOT NULL,
    ManagerID INT,
    StartDate DATE,
    EndDate DATE,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID),
    FOREIGN KEY (ContractID) REFERENCES Contracts(ContractID),
    FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
);

-- 5. Таблиця обладнання
CREATE TABLE Equipment (
    EquipmentID INT PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Status NVARCHAR(50) NOT NULL,
    CurrentDepartmentID INT,
    FOREIGN KEY (CurrentDepartmentID) REFERENCES Departments(DepartmentID),
    CONSTRAINT chk_Status CHECK (Status IN ('available', 'in use', 'under repair'))
);

-- 6. Таблиця проєктних команд 
CREATE TABLE ProjectTeams (
    ProjectID INT,
    EmployeeID INT,
    Role VARCHAR(50),
    PRIMARY KEY (ProjectID, EmployeeID),
    FOREIGN KEY (ProjectID) REFERENCES Projects(ProjectID),
    FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    CONSTRAINT chk_Roles CHECK (Role IN ('Team Lead', 'Technician', 'Designer', 'Lab Assistant', 'Engineer', 'Support Staff'))
);

-- 7. Історія зміни статусів та переміщень обладнання
CREATE TABLE EquipmentHistory (
    EquipmentID INT,
    Status NVARCHAR(50),
    CurrentDepartmentID INT,
    ChangeDate DATE,
    PRIMARY KEY (EquipmentID, ChangeDate),
    FOREIGN KEY (EquipmentID) REFERENCES Equipment(EquipmentID),
    FOREIGN KEY (CurrentDepartmentID) REFERENCES Departments(DepartmentID)
);
GO