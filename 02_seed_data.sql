USE ProjectManagementDB;
GO

INSERT INTO Employees (EmployeeID, FirstName, LastName, Role, DepartmentID, NumOfPatents, EquipmentManaged, Position, BirthDate)
VALUES
(1, 'John', 'Doe', 'Team Lead', 1, 5, 'Laptop, Printer', 'Manager', '1985-01-01'),
(2, 'Jane', 'Smith', 'Technician', 2, 2, 'Laptop', 'Technician', '1990-02-15'),
(3, 'Alice', 'Johnson', 'Designer', 1, 3, 'Drawing Tools', 'Designer', '1992-07-25'),
(4, 'Bob', 'Williams', 'Lab Assistant', 2, 0, 'Lab Equipment', 'Assistant', '1988-10-10'),
(5, 'Charlie', 'Brown', 'Engineer', 1, 4, 'Engineering Tools', 'Engineer', '1984-05-30'),
(6, 'David', 'Wilson', 'Support Staff', 2, 1, 'Printer, Scanner', 'Support', '1995-11-20'),
(7, 'Emily', 'Davis', 'Team Lead', 1, 6, 'Tablet, Printer', 'Manager', '1987-03-05'),
(8, 'Michael', 'Martinez', 'Technician', 2, 0, 'Laptop, Screwdriver', 'Technician', '1991-08-13'),
(9, 'Sarah', 'Garcia', 'Designer', 1, 0, 'Sketching Tools', 'Designer', '1993-04-02'),
(10, 'James', 'Rodriguez', 'Lab Assistant', 2, 1, 'Test Tubes, Lab Coat', 'Assistant', '1989-12-15'),
(11, 'Rachel', 'Lopez', 'Engineer', 1, 3, 'Measuring Instruments', 'Engineer', '1982-09-22'),
(12, 'William', 'Miller', 'Support Staff', 2, 2, 'Fax Machine, Scanner', 'Support', '1996-02-18');

INSERT INTO Departments (DepartmentID, Name, HeadID)
VALUES
(1, 'Engineering', 1),
(2, 'Research', 2),
(3, 'Human Resources', 7),
(4, 'Marketing', 5),
(5, 'Finance', 12);

INSERT INTO Contracts (ContractID, Name, TotalCost, StartDate, EndDate, ManagerID)
VALUES
(1, 'Construction of New Building', 5000000.00, '2024-01-01', '2025-01-01', 1),
(2, 'Research and Development', 2000000.00, '2024-06-01', '2025-06-01', 2),
(3, 'Product Design', 1500000.00, '2024-03-01', '2025-03-01', 5),
(4, 'Employee Training Program', 100000.00, '2024-04-01', '2024-12-31', 7),
(5, 'Marketing Campaign', 300000.00, '2024-02-01', '2024-08-31', 5);

INSERT INTO Projects (ProjectID, Name, Budget, DepartmentID, ContractID, ManagerID, StartDate, EndDate)
VALUES
(1, 'Building Construction', 3000000.00, 1, 1, 1, '2024-01-01', '2024-12-31'),
(2, 'Research on New Materials', 1000000.00, 2, 2, 2, '2024-03-01', '2024-11-30'),
(3, 'Product Development', 1200000.00, 4, 3, 5, '2024-05-01', '2024-09-30'),
(4, 'Employee Training', 80000.00, 3, 4, 7, '2024-07-01', '2024-10-31'),
(5, 'Marketing Strategy', 150000.00, 4, 5, 5, '2024-06-01', '2024-12-31');

INSERT INTO Equipment (EquipmentID, Name, Status, CurrentDepartmentID)
VALUES
(1, 'Excavator', 'in use', 1),
(2, '3D Printer', 'available', 2),
(3, 'Laptop', 'available', 1),
(4, 'Scanner', 'under repair', 2),
(5, 'Desktop Computer', 'in use', 3),
(6, 'Projector', 'available', 4),
(7, 'Conference Phone', 'in use', 5),
(8, 'Test Tubes', 'under repair', 2),
(9, 'CAD Software', 'available', 1),
(10, 'Laboratory Equipment', 'in use', 2);

INSERT INTO ProjectTeams (ProjectID, EmployeeID, Role)
VALUES
(1, 1, 'Team Lead'),
(1, 2, 'Technician'),
(1, 3, 'Designer'),
(2, 4, 'Lab Assistant'),
(2, 5, 'Engineer'),
(2, 6, 'Support Staff'),
(3, 5, 'Engineer'),
(3, 7, 'Team Lead'),
(3, 8, 'Technician'),
(4, 9, 'Designer'),
(4, 10, 'Lab Assistant'),
(5, 11, 'Engineer'),
(5, 12, 'Support Staff');

INSERT INTO EquipmentHistory (EquipmentID, Status, CurrentDepartmentID, ChangeDate)
VALUES
(1, 'in use', 1, '2024-01-01'),
(1, 'under repair', 1, '2024-05-01'),
(2, 'available', 2, '2024-01-01'),
(3, 'available', 1, '2024-01-01'),
(3, 'in use', 1, '2024-06-01'),
(4, 'under repair', 2, '2024-02-01'),
(5, 'in use', 3, '2024-01-01'),
(6, 'available', 4, '2024-01-01'),
(7, 'in use', 5, '2024-02-01'),
(8, 'under repair', 2, '2024-03-01'),
(9, 'available', 1, '2024-04-01'),
(10, 'in use', 2, '2024-05-01');
GO