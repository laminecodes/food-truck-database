# Food Truck Network Database

A relational database for a pop-up food truck network, designed to help the business **maximize profit by optimizing truck schedules across city locations**. Built in MySQL, from data model to working SQL.

*Team project for ISTM 4121 (Database Design & Application), The George Washington University, April 2026.*
*Team: Ava Topolewski, Ameer Hassan, Lamine Diaby, Daniel Nagy*

## The business

- Each truck serves one food style
- Each truck works one location per day
- Trucks rotate locations daily

## Data model

Five core tables, normalized to **Third Normal Form (3NF)**:

| Table | What it stores | Keys |
|---|---|---|
| `Truck` | Each food truck (restaurant name, license number) | `TruckID` (PK) |
| `Location` | Each stop's address, city, state, ZIP | `LocationID` (PK) |
| `Schedule` | When and where each truck operates (date, start and end time) | `ScheduleID` (PK), `TruckID` and `LocationID` (FKs) |
| `MenuItem` | Each truck's food and drink items, price, stock | `MenuItemID` (PK), `TruckID` (FK) |
| `Orders` | Every customer order and payment method | `OrdersID` (PK), `ScheduleID` (FK) |

**Relationships:** a truck has many schedules and many menu items; a location hosts many schedules; each order belongs to one schedule, which ties it to a truck and a location.

We designed it with an ER diagram (Chen notation) and a relational model before writing any SQL.

## Normalization

- **1NF:** every attribute holds a single atomic value
- **2NF:** truck, location, schedule, menu, and order data each live in their own table, so every column depends on its table's whole key
- **3NF:** no transitive dependencies; truck and location details aren't repeated in `Schedule` or `Orders`, they're referenced by ID

## SQL highlights

| Technique | What it does |
|---|---|
| `CREATE SCHEMA` / `CREATE TABLE` | Builds `FoodTruckDataBase` with primary and foreign keys |
| `INSERT` | Loads sample trucks, locations, schedules, menus, and orders |
| `SELECT` | Finds menu items under $5 |
| `UPDATE` | Runs a free-drink promotion |
| `DELETE` | Removes sold-out or discontinued menu items |
| `INNER JOIN` | Combines orders, schedules, trucks, and locations into one view of every sale |
| 4-level nested subquery | Finds the trucks whose orders are above the average order total |
| `CREATE VIEW` | `TruckSalesPerformance`: total orders, average order value, and total revenue per truck, ranked from highest to lowest revenue |

### Example: truck sales performance view

```sql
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

-- Highest-revenue trucks first
SELECT RestaurantName, TotalOrders, TotalRevenue
FROM TruckSalesPerformance
WHERE TotalOrders > 0
ORDER BY TotalRevenue DESC;
```

### Sample results

| Restaurant | Orders | Avg. order value | Revenue |
|---|---|---|---|
| Halal Shack | 3 | $14.32 | $42.95 |
| True Burger | 3 | $13.98 | $41.94 |
| Taco House | 3 | $8.65 | $25.95 |

## Files

| File | Description |
|---|---|
| `food_truck_database.sql` | The full script: schema, sample data, CRUD, joins, subquery, and view. Reconstructed from the code screenshots in our presentation; runs from scratch in MySQL or MariaDB. |

## How to run

Open `food_truck_database.sql` in MySQL Workbench and run the whole script, or from a terminal:

```
mysql -u root -p < food_truck_database.sql
```

## Tools

SQL · MySQL Workbench · ER diagramming
