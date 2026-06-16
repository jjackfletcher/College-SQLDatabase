mysql -u Jack -p

DROP DATABASE IF EXISTS MinervaBuses;
CREATE DATABASE MinervaBuses;
USE MinervaBuses;

CREATE USER 'Jack'@'localhost' IDENTIFIED BY 'password123';
GRANT ALL PRIVILEGES ON MinervaBuses.* TO 'Jack'@'localhost';
FLUSH PRIVILEGES;

USE MinervaBuses;

CREATE TABLE Employee (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Address VARCHAR(100) NOT NULL,
    Telephone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    NI_Number VARCHAR(20) NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    JobTitle VARCHAR(50) NOT NULL,
    DateOfHire DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE BusDriver (
    DriverID INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeID INT,
    Username VARCHAR(50) NOT NULL,
    Password VARCHAR(50) NOT NULL,
    FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID)
) ENGINE=InnoDB;

CREATE INDEX Busdriver_Employeeid ON BusDriver(EmployeeID);
CREATE INDEX Employee_JobTitle ON Employee(JobTitle);

CREATE TABLE DrivingLicence (
    LicenceNumber VARCHAR(50) PRIMARY KEY,
    DriverID INT,
    AcquiredDate DATE NOT NULL,
    ExpiryDate DATE NOT NULL,
    PenaltyPoints INT NOT NULL,
    FOREIGN KEY (DriverID) REFERENCES BusDriver(DriverID)
) ENGINE=InnoDB;

CREATE TABLE Bus (
    BusID INT AUTO_INCREMENT PRIMARY KEY,
    RegistrationNumber VARCHAR(20) NOT NULL,
    Model VARCHAR(50) NOT NULL,
    Manufacturer VARCHAR(50) NOT NULL,
    Weight DECIMAL(10,2) NOT NULL,
    Height DECIMAL(5,2) NOT NULL,
    IsDoubleDecker BOOLEAN NOT NULL,
    Facilities VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE BusRoute (
    RouteID INT AUTO_INCREMENT PRIMARY KEY,
    RouteName VARCHAR(50) NOT NULL,
    IsDisabledFriendly BOOLEAN NOT NULL,
    IsExpress BOOLEAN NOT NULL
) ENGINE=InnoDB;

CREATE TABLE BusStop (
    StopID INT AUTO_INCREMENT PRIMARY KEY,
    StopName VARCHAR(50) NOT NULL,
    Location VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE RouteStop (
    RouteID INT,
    StopID INT,
    StopOrder INT NOT NULL,
    PRIMARY KEY (RouteID, StopID),
    FOREIGN KEY (RouteID) REFERENCES BusRoute(RouteID),
    FOREIGN KEY (StopID) REFERENCES BusStop(StopID)
) ENGINE=InnoDB;

CREATE TABLE Timetable (
    TimetableID INT AUTO_INCREMENT PRIMARY KEY,
    DriverID INT,
    RouteID INT,
    BusID INT,
    DepartureTime TIME NOT NULL,
    DayOfWeek VARCHAR(10) NOT NULL,
    FOREIGN KEY (DriverID) REFERENCES BusDriver(DriverID),
    FOREIGN KEY (RouteID) REFERENCES BusRoute(RouteID),
    FOREIGN KEY (BusID) REFERENCES Bus(BusID)
) ENGINE=InnoDB;

CREATE TABLE EmployeeAudit (
    EmployeeID INT,
    Action_Performed VARCHAR(50),
    DatePerformed DATETIME
) ENGINE=InnoDB;

INSERT INTO Employee (FirstName, LastName, Address, Telephone, Email, NI_Number, Gender, JobTitle, DateOfHire) VALUES
('John', 'Smith', '12 High St', '07111111111', 'john@email.com', 'AB123456C', 'Male', 'Driver', '2022-01-10'),
('Sarah', 'Jones', '34 Park Rd', '07222222222', 'sarah@email.com', 'CD234567D', 'Female', 'Manager', '2021-03-15'),
('Ali', 'Khan', '56 Main St', '07333333333', 'ali@email.com', 'EF345678E', 'Male', 'Driver', '2023-06-01'),
('Emma', 'Brown', '78 Hill St', '07444444444', 'emma@email.com', 'GH456789F', 'Female', 'Driver', '2020-09-20'),
('Tom', 'White', '90 Green Rd', '07555555555', 'tom@email.com', 'IJ567890G', 'Male', 'Mechanic', '2019-11-11');

INSERT INTO BusDriver (EmployeeID, Username, Password) VALUES
(1, 'johnsmith', 'pass123'),
(3, 'alikhan', 'pass123'),
(4, 'emmabrown', 'pass123');

INSERT INTO DrivingLicence (LicenceNumber, DriverID, AcquiredDate, ExpiryDate, PenaltyPoints) VALUES
('LIC123', 1, '2018-01-01', '2027-01-01', 0),
('LIC456', 2, '2017-03-12', '2026-05-10', 3),
('LIC789', 3, '2019-07-20', '2028-09-15', 1);

INSERT INTO Bus (RegistrationNumber, Model, Manufacturer, Weight, Height, IsDoubleDecker, Facilities) VALUES
('BX01ABC', 'ModelX', 'Volvo', 12000, 4.5, TRUE, 'WiFi'),
('BX02DEF', 'ModelY', 'Mercedes', 11000, 4.2, FALSE, 'AC'),
('BX03GHI', 'ModelZ', 'Volvo', 13000, 4.6, TRUE, 'WiFi'),
('BX04JKL', 'ModelA', 'Scania', 12500, 4.4, FALSE, 'AC'),
('BX05MNO', 'ModelB', 'MAN', 11500, 4.3, FALSE, 'None');

INSERT INTO BusRoute (RouteName, IsDisabledFriendly, IsExpress) VALUES
('Route 1', FALSE, TRUE),
('Route 2', FALSE, FALSE),
('Route 3', TRUE, FALSE),
('Route 4', FALSE, TRUE),
('Route 5', FALSE, FALSE);

INSERT INTO BusStop (StopName, Location) VALUES
('Stop A', 'Town Centre'),
('Stop B', 'Station'),
('Stop C', 'Hospital'),
('Stop D', 'School'),
('Stop E', 'Mall');

INSERT INTO RouteStop (RouteID, StopID, StopOrder) VALUES
(1, 1, 1),
(1, 2, 2),
(2, 3, 1),
(3, 4, 1),
(4, 5, 1);

INSERT INTO Timetable (DriverID, RouteID, BusID, DepartureTime, DayOfWeek) VALUES
(1, 1, 1, '08:00:00', 'Monday'),
(2, 2, 2, '09:00:00', 'Monday'),
(3, 3, 3, '10:00:00', 'Monday'),
(1, 4, 1, '14:00:00', 'Monday'),
(3, 5, 3, '15:00:00', 'Monday');

DELIMITER $$

CREATE TRIGGER AfterEmployeeUpdate
AFTER UPDATE ON Employee
FOR EACH ROW
BEGIN
    INSERT INTO EmployeeAudit (EmployeeID, Action_Performed, DatePerformed)
    VALUES (OLD.EmployeeID, 'UPDATE', NOW());
END $$

CREATE TRIGGER ValidateUsername
BEFORE INSERT ON BusDriver
FOR EACH ROW
BEGIN
    IF NEW.Username = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username cannot be empty';
    END IF;
END $$

DELIMITER ;

UPDATE Employee SET FirstName = 'Updated' WHERE EmployeeID = 1;
DELETE FROM BusStop WHERE StopID = 5;

INSERT INTO EmployeeAudit (EmployeeID, Action_Performed, DatePerformed) VALUES (2, 'Manual Insert', NOW());

SELECT * FROM Employee WHERE JobTitle = 'Driver';
SELECT * FROM Employee WHERE FirstName LIKE 'J%';
SELECT * FROM Bus WHERE Manufacturer IN ('Volvo');
SELECT * FROM Employee WHERE JobTitle = 'Driver' AND Gender = 'Male';
SELECT * FROM BusRoute WHERE IsExpress = TRUE OR IsDisabledFriendly = TRUE;

SELECT Employee.FirstName, Employee.LastName, BusDriver.Username
FROM BusDriver
INNER JOIN Employee ON BusDriver.EmployeeID = Employee.EmployeeID
WHERE Employee.EmployeeID = 1;

SELECT * FROM EmployeeAudit;