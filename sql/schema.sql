
-- ==========================================
-- RETAILPULSE BI - DATABASE SCHEMA
-- Star Schema Data Warehouse
-- ==========================================

PRAGMA foreign_keys = ON;

-- Drop existing tables
DROP TABLE IF EXISTS FactSales;
DROP TABLE IF EXISTS DimDate;
DROP TABLE IF EXISTS DimProduct;
DROP TABLE IF EXISTS DimCustomer;
DROP TABLE IF EXISTS DimRegion;

-- ==========================================
-- DIMENSION TABLES
-- ==========================================

CREATE TABLE DimProduct (
    ProductID INTEGER PRIMARY KEY,
    ProductName TEXT NOT NULL,
    Category TEXT NOT NULL,
    UnitCost REAL NOT NULL,
    UnitPrice REAL NOT NULL
);

CREATE TABLE DimCustomer (
    CustomerID INTEGER PRIMARY KEY,
    CustomerName TEXT NOT NULL,
    Segment TEXT NOT NULL,
    RegionID INTEGER NOT NULL
);

CREATE TABLE DimRegion (
    RegionID INTEGER PRIMARY KEY,
    RegionName TEXT NOT NULL
);

CREATE TABLE DimDate (
    DateKey INTEGER PRIMARY KEY,
    DateValue TEXT NOT NULL UNIQUE,
    Year INTEGER NOT NULL,
    Quarter INTEGER NOT NULL,
    Month INTEGER NOT NULL,
    MonthName TEXT NOT NULL,
    Day INTEGER NOT NULL
);

-- ==========================================
-- FACT TABLE
-- ==========================================

CREATE TABLE FactSales (
    SalesID INTEGER PRIMARY KEY,
    OrderID TEXT NOT NULL UNIQUE,
    OrderDate TEXT NOT NULL,
    DateKey INTEGER NOT NULL,
    ProductID INTEGER NOT NULL,
    CustomerID INTEGER NOT NULL,
    RegionID INTEGER NOT NULL,
    Quantity INTEGER NOT NULL,
    UnitPrice REAL NOT NULL,
    UnitCost REAL NOT NULL,
    Discount REAL NOT NULL,
    SalesAmount REAL NOT NULL,
    CostAmount REAL NOT NULL,
    Profit REAL NOT NULL,

    FOREIGN KEY (DateKey)
        REFERENCES DimDate(DateKey),

    FOREIGN KEY (ProductID)
        REFERENCES DimProduct(ProductID),

    FOREIGN KEY (CustomerID)
        REFERENCES DimCustomer(CustomerID),

    FOREIGN KEY (RegionID)
        REFERENCES DimRegion(RegionID),

    CHECK (Quantity > 0),
    CHECK (UnitPrice > 0),
    CHECK (UnitCost > 0),
    CHECK (Discount >= 0 AND Discount <= 1)
);

-- ==========================================
-- INDEXES
-- ==========================================

CREATE INDEX idx_sales_date
ON FactSales(DateKey);

CREATE INDEX idx_sales_product
ON FactSales(ProductID);

CREATE INDEX idx_sales_customer
ON FactSales(CustomerID);

CREATE INDEX idx_sales_region
ON FactSales(RegionID);
