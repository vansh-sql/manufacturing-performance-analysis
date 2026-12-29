--  Drop Database if exists production_line_efficiency;
CREATE DATABASE IF NOT EXISTS production_line_efficiency;
USE production_line_efficiency;

CREATE TABLE DimDate (
DateKey INT PRIMARY KEY,
FullDate DATE NOT NULL UNIQUE,
Year INT NOT NULL ,
Quarter varchar(20) NOT NULL,
 MonthNumber smallint NOT NULL,
MonthName VARCHAR(20) NOT NULL,
DayNumber smallint NOT NULL,
    DayName VARCHAR(20) NOT NULL,
    IsWeekend BOOLEAN NOT NULL);

select * From DimDate;

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimDate.csv'
INTO TABLE DimDate
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(DateKey, @DateVar, Year, Quarter, MonthNumber, MonthName, @dummy1, @dummy2, DayNumber, DayName, @WeekendVar)
SET FullDate = STR_TO_DATE(@DateVar, '%d-%m-%Y'), IsWeekend = IF(UPPER(TRIM(@WeekendVar)) = 'TRUE', 1, 0);


CREATE TABLE DimDefectType (
    DefectTypeID INT AUTO_INCREMENT PRIMARY KEY,
    DefectName VARCHAR(100),
    Severity VARCHAR(50));

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimDefectType.csv'
INTO TABLE DimDefectType
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

Select * From DimDefectType;


CREATE TABLE DimDowntimeReason (
DowntimeReasonID INT PRIMARY KEY,
ReasonName VARCHAR(100),
    ReasonCategory VARCHAR(100));

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimDowntimeReason.csv'
INTO TABLE DimDowntimeReason
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

Select * From DimDowntimeReason;


CREATE TABLE DimPlant (
PlantID INT PRIMARY KEY,
PlantName VARCHAR(100),
Country VARCHAR(100),
Region VARCHAR(100),
City VARCHAR(100));

Select * From DimPlant;
LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimPlant.csv'
INTO TABLE DimPlant
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


CREATE TABLE DimProduct (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    ProductCategory VARCHAR(100),
    UnitCost DECIMAL(10,2));

Select * From DimProduct;
Select Count(*) From DimProduct;

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimProduct.csv'
INTO TABLE DimProduct
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


CREATE TABLE DimShift (
ShiftID INT PRIMARY KEY,
    ShiftName VARCHAR(50 ),
    StartTime TIME,
    EndTime TIME);

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimShift.csv'
INTO TABLE DimShift
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

Select * From DimShift;


CREATE TABLE DimMachine (
    MachineID INT PRIMARY KEY,
    MachineName VARCHAR(100),
    MachineType VARCHAR(100),
    PlantID INT,
    InstallYear INT,
    Capacity_UnitsPerHour INT,
    FOREIGN KEY (PlantID)
        REFERENCES DimPlant(PlantID));

Select * From DimMachine;

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/DimMachine.csv'
INTO TABLE DimMachine
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


CREATE TABLE FactDefects (
DefectID INT PRIMARY KEY,
DateKey INT NOT NULL,
PlantID INT NOT NULL,
MachineID INT NOT NULL,
ProductID INT NOT NULL,
DefectTypeID INT NOT NULL,
DefectCount INT NOT NULL);
    
Select Count(*) From FactDefects;
LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/FactDefects.csv'
INTO TABLE FactDefects
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


CREATE TABLE FactDowntime (
    DowntimeID INT PRIMARY KEY,
DateKey INT NOT NULL,
     PlantID INT NOT NULL,
    MachineID INT NOT  NULL,
    ShiftID INT NOT  NULL,
    DowntimeReasonID INT NOT NULL,
    Downtime_Hours DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (PlantID)
REFERENCES DimPlant (PlantID),
FOREIGN KEY (MachineID)
REFERENCES DimMachine (MachineID),
FOREIGN KEY (ShiftID) REFERENCES DimShift(ShiftID),
FOREIGN KEY (DowntimeReasonID)
    REFERENCES DimDowntimeReason(DowntimeReasonID));

select * From FactDowntime;

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/FactDowntime.csv'
INTO TABLE FactDowntime
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select Count(*) From FactDowntime;
CREATE TABLE FactInventory (
    InventoryID INT PRIMARY KEY,
    DateKey INT NOT NULL,
PlantID INT NOT NULL,
ProductID INT NOT NULL,
StockOnHand INT NOT NULL,
    ReorderPoint INT NOT NULL,
Status VARCHAR(30) NOT NULL,
    FOREIGN KEY (PlantID)
        REFERENCES DimPlant(PlantID),
    FOREIGN KEY (ProductID)
    REFERENCES DimProduct(ProductID));

select * From FactInventory;

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/FactInventory.csv'
INTO TABLE FactInventory
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


CREATE TABLE FactProduction (
    ProductionID INT PRIMARY KEY,
    DateKey INT NOT NULL,
    PlantID int NOT NULL,
    ShiftID int NOT NULL,
    MachineID int NOT NULL,
    ProductID INT NOT NULL,
    PlannedProductionTime_Min DECIMAL(10,2) NOT NULL,
    OperatingTime_Min DECIMAL(10,2) NOT NULL,
    IdealCycleTime_Min DECIMAL(10,4) NOT NULL,
    TotalUnitsProduced INT NOT NULL,
    GoodUnits INT NOT NULL,
    TargetUnits INT NOT NULL,
FOREIGN KEY (PlantID)
        REFERENCES DimPlant(PlantID),
    FOREIGN KEY (ShiftID)
        REFERENCES DimShift(ShiftID),
    FOREIGN KEY (MachineID)
        REFERENCES DimMachine(MachineID),
    FOREIGN KEY (ProductID)
        REFERENCES DimProduct(ProductID)
    );

LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/FactProduction.csv'
INTO TABLE FactProduction
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select * From FactProduction;
select Count(*) From FactProduction;


CREATE TABLE FactMaintenance (
    MaintenanceID INT PRIMARY KEY,
    DateKey INT NOT NULL,
    MachineID INT NOT NULL,
    PlantID INT NOT NULL,
    AlertType VARCHAR(100) NOT NULL,
    Priority VARCHAR(50) NOT NULL,
    Status VARCHAR(50) NOT NULL,
    EstimatedHours DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
    FOREIGN KEY (MachineID) REFERENCES DimMachine(MachineID),
    FOREIGN KEY (PlantID) REFERENCES DimPlant(PlantID));

select * From FactMaintenance;
LOAD DATA LOCAL INFILE 'C:/Production_manufa_Data _Analysis/Data sets/FactMaintenance.csv'
INTO TABLE FactMaintenance
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select Count(*) From FactMaintenance;


-- Q1. What is the total number of records in each table?
SELECT 'DimDate' AS TableName, COUNT(*) AS TotalRecords FROM DimDate UNION ALL
SELECT 'DimProduct', COUNT(*) FROM DimProduct UNION ALL
SELECT 'DimPlant', COUNT(*) FROM DimPlant
UNION ALL
SELECT 'DimMachine', COUNT(*) FROM DimMachine
UNION ALL
SELECT 'DimShift', COUNT(*) FROM DimShift
UNION ALL
SELECT 'DimDefectType', COUNT(*) FROM DimDefectType
UNION ALL
SELECT 'DimDowntimeReason', COUNT(*) FROM DimDowntimeReason
UNION ALL
SELECT 'FactProduction', COUNT(*) FROM FactProduction
UNION ALL
SELECT 'FactDefects', COUNT(*) FROM FactDefects
UNION ALL
SELECT 'FactDowntime', COUNT(*) FROM FactDowntime
UNION ALL
SELECT 'FactInventory', COUNT(*) FROM FactInventory UNION ALL
SELECT 'FactMaintenance', COUNT(*) FROM FactMaintenance;


-- Q.2 of 5: Date Range Validation
SELECT MIN(FullDate) AS StartDate, MAX(FullDate) AS EndDate,COUNT(*) AS TotalDates
FROM DimDate;


-- Q3. Are all foreign key relationships valid across the fact and dimension tables?
SELECT 'FactProduction - DimDate' AS Relationship,COUNT(*) AS UnmatchedRecords
FROM FactProduction f LEFT JOIN DimDate d ON f.DateKey = d.DateKey
WHERE d.DateKey IS NULL
UNION ALL
SELECT 'FactProduction - DimPlant', COUNT(*)
FROM FactProduction f LEFT JOIN DimPlant d ON f.PlantID = d.PlantID
WHERE d.PlantID IS NULL
UNION ALL
SELECT 'FactProduction - DimMachine', COUNT(*)
FROM FactProduction f LEFT JOIN DimMachine d ON f.MachineID = d.MachineID
WHERE d.MachineID IS NULL
UNION ALL
SELECT 'FactProduction - DimProduct', COUNT(*)
FROM FactProduction f LEFT JOIN DimProduct d ON f.ProductID = d.ProductID
WHERE d.ProductID IS NULL
UNION ALL
SELECT 'FactProduction - DimShift', COUNT(*)
FROM FactProduction f LEFT JOIN DimShift d ON f.ShiftID = d.ShiftID
WHERE d.ShiftID IS NULL
UNION ALL
SELECT 'FactDefects - DimDefectType', COUNT(*)
FROM FactDefects f LEFT JOIN DimDefectType d ON f.DefectTypeID = d.DefectTypeID
WHERE d.DefectTypeID IS NULL
UNION ALL
SELECT 'FactDowntime - DimDowntimeReason', COUNT(*)
FROM FactDowntime f LEFT JOIN DimDowntimeReason d ON f.DowntimeReasonID = d.DowntimeReasonID
WHERE d.DowntimeReasonID IS NULL
UNION ALL
SELECT 'FactMaintenance - DimMachine', COUNT(*)
FROM FactMaintenance f LEFT JOIN DimMachine d ON f.MachineID = d.MachineID
WHERE d.MachineID IS NULL;

-- Q4. Production and Defect Reconciliation
SELECT(SELECT SUM(TotalUnitsProduced)
FROM FactProduction) AS TotalProduced,
(SELECT SUM(GoodUnits) 
FROM FactProduction) AS TotalGoodUnits,
(SELECT SUM(DefectCount) FROM FactDefects) AS TotalDefects,
(SELECT SUM(TotalUnitsProduced - GoodUnits)
FROM FactProduction) AS ProductionDifference;


-- Module 2 – Production Planning & Performance

-- Q5. Check duplicate patterns in FactDefects
SELECT DateKey, PlantID, MachineID, ProductID, DefectTypeID,
COUNT(*) AS RepeatedRecords
FROM FactDefects
GROUP BY DateKey, PlantID, MachineID, ProductID, DefectTypeID
HAVING COUNT(*) > 1
ORDER BY RepeatedRecords DESC;


-- Q6. Overall Production vs Target
SELECT SUM(TotalUnitsProduced) AS TotalActualProduction, SUM(TargetUnits) AS TotalTargetProduction,
    SUM(TotalUnitsProduced) - SUM(TargetUnits) AS ProductionVariance,
    ROUND(SUM(TotalUnitsProduced) * 100.0 / SUM(TargetUnits), 2) AS TargetAchievementPercentage
FROM FactProduction;


-- Q7. How does target achievement vary over time
SELECT d.Year, d.MonthNumber, d.MonthName,
SUM(f.TotalUnitsProduced) AS ActualProduction,
   SUM(f.TargetUnits) AS TargetProduction,
ROUND(SUM(f.TotalUnitsProduced) * 100.0 /SUM(f.TargetUnits), 2) AS TargetAchievementPercentage
FROM FactProduction f
  JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY d.Year, d.MonthNumber, d.MonthName
ORDER BY d.Year, d.MonthNumber;


-- Q8. What is the production variance between actual and target production across different quarters
SELECT d.Year, d.Quarter,
SUM(f.TargetUnits) AS TargetProduction,
SUM(f.TotalUnitsProduced) AS ActualProduction ,
SUM(f.TotalUnitsProduced) - SUM(f.TargetUnits) AS ProductionVariance
FROM FactProduction f
JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY d.Year, d.Quarter
ORDER BY d.Year, d.Quarter;


-- Q9. Good Production Output Trend
SELECT d.Year, d.Quarter,
SUM(f.GoodUnits) AS TotalGoodUnits FROM FactProduction f
JOIN DimDate d  ON f.DateKey = d.DateKey
GROUP BY d.Year, d.Quarter
ORDER BY d.Year, d.Quarter;


-- Q10. Which shifts contribute most to total production?
SELECT s.ShiftName, SUM(f.TotalUnitsProduced) AS TotalProduction, SUM(f.GoodUnits) AS GoodUnits
FROM FactProduction f
JOIN DimShift s ON f.ShiftID = s.ShiftID
GROUP BY s.ShiftName
ORDER BY TotalProduction DESC;


-- Module 3 – Product & Plant Performance

-- Q11. Which plant contributes the highest production?
SELECT p.PlantName, SUM(f.TotalUnitsProduced) AS TotalProduction,
SUM(f.GoodUnits) AS  GoodUnits FROM FactProduction f
JOIN DimPlant p ON f.PlantID =  p.PlantID
GROUP BY p.PlantName
ORDER BY TotalProduction DESC;


-- Q12. Which plants are achieving their production targets
SELECT p.PlantName, SUM(f.TotalUnitsProduced) AS ActualProduction,
SUM(f.TargetUnits) AS TargetProduction,
ROUND(SUM(f.TotalUnitsProduced) * 100.0 / SUM(f.TargetUnits), 2) AS TargetAchievement FROM FactProduction f
JOIN DimPlant p ON f.PlantID = p.PlantID
GROUP BY p.PlantName
ORDER BY TargetAchievement DESC;


-- Q13. Which product categories contribute the most to total production
SELECT p.ProductCategory,
SUM(f.TotalUnitsProduced) AS TotalProduction,
     SUM(f.GoodUnits) AS GoodUnits
FROM FactProduction f
JOIN DimProduct p ON f.ProductID = p.ProductID
GROUP BY p.ProductCategory
ORDER BY TotalProduction DESC;


-- Q14. Which products are underperforming against their production targets?
SELECT p.ProductName, SUM(f.TotalUnitsProduced) AS ActualProduction,
 SUM(f.TargetUnits) AS TargetProduction,
ROUND(SUM(f.TotalUnitsProduced) * 100.0 / SUM(f.TargetUnits), 2) AS TargetAchievement
FROM FactProduction f
JOIN DimProduct p ON f.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TargetAchievement ASC;


-- SELECT  p.ProductID,  p.ProductName
-- FROM DimProduct p
-- LEFT JOIN FactProduction f ON p.ProductID = f.ProductID
-- WHERE f.ProductID IS NULL;


-- Q15. How does production vary across different plant and product combinations?
SELECT pl.PlantName, pr.ProductCategory, SUM(f.TotalUnitsProduced) AS TotalProduction,
SUM(f.GoodUnits) AS GoodUnits FROM FactProduction f
JOIN DimPlant pl ON f.PlantID = pl.PlantID
JOIN DimProduct pr ON f.ProductID = pr.ProductID
GROUP BY pl.PlantName, pr.ProductCategory
ORDER BY pl.PlantName, TotalProduction DESC;


-- Module 4 – Machine Efficiency & OEE Analysis
-- select * From FactProduction;

-- Q16. Which machines contribute the highest and lowest production?
SELECT m.MachineName,SUM(f.TotalUnitsProduced) AS TotalProduction,
 SUM(f.GoodUnits) AS GoodUnits FROM FactProduction f
JOIN DimMachine m
ON f.MachineID = m.MachineID
GROUP BY m.MachineName
ORDER BY TotalProduction DESC;


-- Q17. Which machines have the highest and lowest good production percentage?
SELECT m.MachineName, SUM(f.TotalUnitsProduced) AS TotalProduction,
SUM(f.GoodUnits) AS GoodUnits,
ROUND( SUM(f.GoodUnits) * 100.0 /SUM(f.TotalUnitsProduced), 2) AS GoodProductionPercentage
FROM FactProduction f
JOIN DimMachine m
    ON f.MachineID = m.MachineID
GROUP BY m.MachineName
ORDER BY GoodProductionPercentage DESC;

-- Q18. Which machine types contribute the highest production?
SELECT m.MachineType, SUM(f.TotalUnitsProduced) AS TotalProduction,
SUM(f.GoodUnits) AS GoodUnits
FROM FactProduction f
JOIN DimMachine m
ON f.MachineID = m.MachineID
GROUP BY m.MachineType
ORDER BY TotalProduction DESC;


-- DESCRIBE FactDowntime;

-- Q19. Plant-wise Downtime Analysis
SELECT p.PlantName, ROUND(SUM(d.Downtime_Hours), 2) AS TotalDowntimeHours
FROM FactDowntime d
JOIN DimPlant p
ON d.PlantID = p.PlantID
GROUP BY p.PlantName
ORDER BY TotalDowntimeHours DESC;


-- Q20. Which machine types experience the highest downtime?
SELECT m.MachineType,
ROUND(SUM(d.Downtime_Hours), 2) AS TotalDowntimeHours
FROM FactDowntime d
JOIN DimMachine m
ON d.MachineID = m.MachineID
GROUP BY m.MachineType
ORDER BY TotalDowntimeHours DESC;


-- Module 5 – Downtime & Maintenance Analysis

-- Q21. What are the major reasons for production downtime?
SELECT r.ReasonName,
ROUND(SUM(f.Downtime_Hours), 2) AS TotalDowntimeHours
FROM FactDowntime f
JOIN DimDowntimeReason r
ON f.DowntimeReasonID = r.DowntimeReasonID
GROUP BY r.ReasonName
ORDER BY TotalDowntimeHours DESC;


-- Q22. Which maintenance alert priorities occur most frequently?
SELECT Priority, COUNT(*) AS TotalMaintenanceAlerts
FROM FactMaintenance
GROUP BY Priority
ORDER BY TotalMaintenanceAlerts DESC;


-- Q23. What is the maintenance status distribution?
SELECT Status, COUNT(*) AS TotalAlerts
FROM FactMaintenance
GROUP BY Status
ORDER BY TotalAlerts DESC;


-- Q24. Which plants have the highest maintenance alerts?
SELECT p.PlantName, COUNT(*) AS TotalMaintenanceAlerts
FROM FactMaintenance f
JOIN DimPlant p
ON f.PlantID = p.PlantID
GROUP BY p.PlantName
ORDER BY TotalMaintenanceAlerts DESC;


-- Q25. Which machines have the highest maintenance alert frequency?
SELECT m.MachineName, COUNT(*) AS TotalMaintenanceAlerts
FROM FactMaintenance f
JOIN DimMachine m
ON f.MachineID = m.MachineID
GROUP BY m.MachineName
ORDER BY TotalMaintenanceAlerts DESC;


-- Module 6 – Quality & Defect Analysis

-- Q26. Which defect types contribute the most defects?
SELECT t.DefectName,COUNT(*) AS TotalDefectRecords, SUM(d.DefectCount) AS TotalDefects
FROM FactDefects d
JOIN DimDefectType t
ON d.DefectTypeID = t.DefectTypeID
GROUP BY t.DefectName
ORDER BY TotalDefects DESC;


-- Q27. Which plants have the highest number of defects?
SELECT p.PlantName, SUM(d.DefectCount) AS TotalDefects FROM FactDefects d
JOIN DimPlant p
    ON d.PlantID = p.PlantID
GROUP BY p.PlantName
ORDER BY TotalDefects DESC;


-- Q28. Which plant has the highest defect rate
WITH PlantDefects AS (
SELECT PlantID, SUM(DefectCount) AS TotalDefects
FROM FactDefects
    GROUP BY PlantID),
PlantProduction AS ( SELECT PlantID,
        SUM(TotalUnitsProduced) AS TotalProduction
    FROM FactProduction
    GROUP BY PlantID)
SELECT p.PlantName, d.TotalDefects, pr.TotalProduction,
ROUND(d.TotalDefects * 100.0 / pr.TotalProduction, 2) AS DefectRatePercentage
FROM PlantDefects d
JOIN PlantProduction pr ON d.PlantID = pr.PlantID
JOIN DimPlant p ON p.PlantID = d.PlantID
ORDER BY DefectRatePercentage DESC;


-- Q29. How are defects distributed across different severity levels
SELECT t.Severity,
SUM(d.DefectCount) AS TotalDefects
FROM FactDefects d
JOIN DimDefectType t ON d.DefectTypeID = t.DefectTypeID
GROUP BY t.Severity
ORDER BY TotalDefects DESC;


-- Module 7 – Inventory & Operational Risk Analysis

-- Q30. Which products have the highest defect rates?
WITH ProductDefects AS (
    SELECT ProductID, SUM(DefectCount) AS TotalDefects
    FROM FactDefects
    GROUP BY ProductID
),
ProductProduction AS (
    SELECT ProductID, SUM(TotalUnitsProduced) AS TotalProduction
    FROM FactProduction
    GROUP BY ProductID
)
SELECT p.ProductName, d.TotalDefects, f.TotalProduction,
ROUND(d.TotalDefects * 100.0 / f.TotalProduction, 2) AS DefectRatePercentage
FROM ProductDefects d
JOIN ProductProduction f ON d.ProductID = f.ProductID
JOIN DimProduct p ON d.ProductID = p.ProductID
ORDER BY DefectRatePercentage DESC;


-- Q31. Which products have the highest inventory levels
SELECT p.ProductName, SUM(i.StockOnHand) AS TotalStock
FROM FactInventory i
JOIN DimProduct p
ON i.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY TotalStock DESC;


-- Q32. Which products have inventory below their reorder point
SELECT p.ProductName, COUNT(*) AS LowStockRecords,
SUM(i.StockOnHand) AS TotalStock,
SUM(i.ReorderPoint) AS TotalReorderPoint
FROM FactInventory i
JOIN DimProduct p
ON i.ProductID = p.ProductID
WHERE i.StockOnHand < i.ReorderPoint
GROUP BY p.ProductName
ORDER BY LowStockRecords DESC;


-- Q33. Which plants have the highest inventory levels?
SELECT p.PlantName,
SUM(i.StockOnHand) AS TotalStock
FROM FactInventory i
JOIN DimPlant p
ON i.PlantID = p.PlantID
GROUP BY p.PlantName
ORDER BY TotalStock DESC;

-- Q34. What is the distribution of inventory status?
SELECT Status, COUNT(*) AS TotalRecords,
SUM(StockOnHand) AS TotalStock
FROM FactInventory
GROUP BY Status
ORDER BY TotalRecords DESC;

-- Q35. Which plants have the highest number of critical inventory records
SELECT p.PlantName, COUNT(*) AS CriticalInventoryRecords,
SUM(i.StockOnHand) AS CriticalStock
FROM FactInventory i
JOIN DimPlant p
ON i.PlantID = p.PlantID
WHERE i.Status = 'CRITICAL'
GROUP BY p.PlantName
ORDER BY CriticalInventoryRecords DESC;
