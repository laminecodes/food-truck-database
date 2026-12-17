-- =============================================================
-- Food Truck Network Database
-- ISTM 4121 (Database Design & Application), GWU, April 2026
-- Team: Ava Topolewski, Ameer Hassan, Lamine Diaby, Daniel Nagy
--
-- Reconstructed from the code screenshots in our project
-- presentation. One change so the script runs cleanly from
-- scratch: the Orders rows reference ScheduleIDs 1-3. (The
-- database in the presentation used 7-9 because the schedule
-- rows had been inserted more than once.)
-- =============================================================

CREATE SCHEMA FoodTruckDataBase;
USE FoodTruckDataBase;

-- -------------------------------------------------------------
-- Tables
-- -------------------------------------------------------------

-- Truck
CREATE TABLE Truck (
    TruckID INT PRIMARY KEY AUTO_INCREMENT,
    RestaurantName VARCHAR(255) NOT NULL,
    LicenseNo VARCHAR(50) UNIQUE
);

-- Location
CREATE TABLE Location (
    LocationID INT PRIMARY KEY AUTO_INCREMENT,
    Address VARCHAR(255),
    City VARCHAR(25),
    State VARCHAR(25),
    Zip VARCHAR(10)
);

-- Schedule
CREATE TABLE Schedule (
    ScheduleID INT PRIMARY KEY AUTO_INCREMENT,
    LocationID INT NOT NULL,
    TruckID INT NOT NULL,
    ScheduleDate DATE,
    StartTime TIME,
    EndTime TIME,

    FOREIGN KEY (LocationID) REFERENCES Location(LocationID),
    FOREIGN KEY (TruckID) REFERENCES Truck(TruckID)
);

-- MenuItem
CREATE TABLE MenuItem (
    MenuItemID INT PRIMARY KEY AUTO_INCREMENT,
    StockQuantity INT NOT NULL DEFAULT 0,
    TruckID INT NOT NULL,
    ItemName VARCHAR(255) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (TruckID) REFERENCES Truck(TruckID)
);

-- Orders
CREATE TABLE Orders (
    OrdersID INT PRIMARY KEY AUTO_INCREMENT,
    ScheduleID INT NOT NULL,
    TotalAmount DECIMAL(10,2),
    PaymentMethod VARCHAR(50),

    FOREIGN KEY (ScheduleID) REFERENCES Schedule(ScheduleID)
);

-- -------------------------------------------------------------
-- Sample data (INSERT)
-- -------------------------------------------------------------

INSERT INTO Truck(RestaurantName, LicenseNo) VALUES ('True Burger', 'DC-1234');
INSERT INTO Truck(RestaurantName, LicenseNo) VALUES ('Taco House', 'VA-99V8');
INSERT INTO Truck(RestaurantName, LicenseNo) VALUES ('Halal Shack', 'MD-1277');

INSERT INTO Location(Address, City, State, Zip) VALUES ('2121 H St', 'Washington', 'District of Columbia', '20052');
INSERT INTO Location(Address, City, State, Zip) VALUES ('2301 I St', 'Washington', 'District of Columbia', '20037');
INSERT INTO Location(Address, City, State, Zip) VALUES ('1900 F St', 'Washington', 'District of Columbia', '20052');

INSERT INTO Schedule(LocationID, TruckID, ScheduleDate, StartTime, EndTime) VALUES
(1, 1, '2026-04-20', '11:00:00', '15:00:00'),
(2, 2, '2026-04-20', '12:00:00', '17:00:00'),
(3, 3, '2026-04-20', '10:00:00', '14:00:00');

INSERT INTO MenuItem (StockQuantity, TruckID, ItemName, Price) VALUES
(50, 1, 'Classic Burger', 8.99),
(50, 1, 'Cheeseburger', 9.99),
(50, 1, 'Fries', 3.99),
(50, 2, 'Taco', 4.99),
(50, 2, 'Quesadilla', 7.99),
(50, 2, 'Chips and Salsa', 2.99),
(50, 3, 'Chicken Over Rice', 10.99),
(50, 3, 'Falafel Wrap', 8.99),
(50, 3, 'Lemonade', 2.99);

INSERT INTO Orders (ScheduleID, TotalAmount, PaymentMethod) VALUES
(1, 18.97, 'GWorld'),
(1, 8.99, 'GWorld'),
(1, 13.98, 'Card'),
(2, 12.98, 'Cash'),
(2, 7.98, 'Card'),
(2, 4.99, 'Cash'),
(3, 19.98, 'Card'),
(3, 10.99, 'Cash'),
(3, 11.98, 'Card');

-- -------------------------------------------------------------
-- CRUD
-- -------------------------------------------------------------

-- SELECT: menu items under $5
SELECT ItemName, Price, StockQuantity
FROM MenuItem
WHERE Price < 5.00;

-- UPDATE: free drink promotion
UPDATE MenuItem
SET Price = 0.00
WHERE ItemName = 'Lemonade';

-- DELETE: remove a sold-out / discontinued item
DELETE FROM MenuItem WHERE ItemName = 'Fries';

SELECT * FROM MenuItem;

-- -------------------------------------------------------------
-- JOINS: every order with its truck, location, and date
-- -------------------------------------------------------------

SELECT
    Orders.OrdersID,
    Truck.RestaurantName,
    Location.Address,
    Orders.TotalAmount,
    Orders.PaymentMethod,
    Schedule.ScheduleDate
FROM Orders
INNER JOIN Schedule ON Orders.ScheduleID = Schedule.ScheduleID
INNER JOIN Truck ON Schedule.TruckID = Truck.TruckID
INNER JOIN Location ON Schedule.LocationID = Location.LocationID;

-- -------------------------------------------------------------
-- SUBQUERY: trucks with above-average order totals (4 layers)
--   innermost: average total of all orders
--   third:     orders above that average
--   second:    the schedules those orders belong to
--   outer:     the restaurant names of those trucks
-- -------------------------------------------------------------

SELECT RestaurantName
FROM Truck
WHERE Truck.TruckID IN (
    SELECT Schedule.TruckID
    FROM Schedule
    WHERE Schedule.ScheduleID IN (
        SELECT Orders.ScheduleID
        FROM Orders
        WHERE Orders.TotalAmount > (
            SELECT AVG(TotalAmount) FROM Orders
        )
    )
);

-- -------------------------------------------------------------
-- VIEW: truck sales performance
-- -------------------------------------------------------------

CREATE VIEW TruckSalesPerformance AS
SELECT
    Truck.TruckID,
    Truck.RestaurantName,
    COUNT(Orders.OrdersID) AS TotalOrders,
    COALESCE(AVG(Orders.TotalAmount), 0) AS AverageOrderValue,
    COALESCE(SUM(Orders.TotalAmount), 0) AS TotalRevenue
FROM Truck
LEFT JOIN Schedule ON Truck.TruckID = Schedule.TruckID
LEFT JOIN Orders ON Schedule.ScheduleID = Orders.ScheduleID
GROUP BY Truck.TruckID, Truck.RestaurantName;

SELECT * FROM TruckSalesPerformance;

-- Highest-revenue trucks first
SELECT RestaurantName, TotalOrders, TotalRevenue
FROM TruckSalesPerformance
WHERE TotalOrders > 0
ORDER BY TotalRevenue DESC;
