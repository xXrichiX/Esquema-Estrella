


CREATE DATABASE IF NOT EXISTS DW_Northwind;
USE DW_Northwind;

CREATE TABLE Products (
    ProductID   INT NOT NULL PRIMARY KEY,
    ProductName VARCHAR(50) NOT NULL,
    Category    VARCHAR(50) NOT NULL
);

CREATE TABLE Customers (
    CustomerID  INT NOT NULL PRIMARY KEY,
    CompanyName VARCHAR(50) NOT NULL,
    City        VARCHAR(50) NOT NULL,
    Country     VARCHAR(50) NOT NULL
);

CREATE TABLE Employees (
    EmployeeID INT NOT NULL PRIMARY KEY,
    FirstName  VARCHAR(50) NOT NULL,
    LastName   VARCHAR(50) NOT NULL,
    Reports    INT NULL
);

CREATE TABLE Suppliers (
    SupplierID  INT NOT NULL PRIMARY KEY,
    CompanyName VARCHAR(50) NOT NULL,
    Country     VARCHAR(50) NOT NULL
);

CREATE TABLE Time (
    ID    INT AUTO_INCREMENT PRIMARY KEY,
    Date  DATE NOT NULL UNIQUE,
    Year  INT NOT NULL,
    Month INT NOT NULL,
    Day   INT NOT NULL
);

CREATE TABLE Orders (
    ProductID  INT NOT NULL,
    CustomerID INT NOT NULL,
    EmployeeID INT NOT NULL,
    SupplierID INT NOT NULL,
    TimeID     INT NOT NULL,
    Price      DOUBLE NOT NULL,
    Amount     INT NOT NULL,
    CONSTRAINT FK_Orders_Products  FOREIGN KEY (ProductID)  REFERENCES Products(ProductID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    CONSTRAINT FK_Orders_Employees FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    CONSTRAINT FK_Orders_Suppliers FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    CONSTRAINT FK_Orders_Time      FOREIGN KEY (TimeID)     REFERENCES Time(ID)
);




------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


USE DW_Northwind;

SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE Orders;
TRUNCATE TABLE Employees;
TRUNCATE TABLE Suppliers;
TRUNCATE TABLE Products;
TRUNCATE TABLE Customers;
TRUNCATE TABLE `Time`;

SET FOREIGN_KEY_CHECKS = 1;


--------------------------------------------------------------------------------------------------------------------------------------------------


INSERT INTO DW_Northwind.Products (ProductID, ProductName, Category)
SELECT id, product_name, category
FROM northwind.products;

INSERT INTO DW_Northwind.Customers (CustomerID, CompanyName, City, Country)
SELECT id, company, city, country_region
FROM northwind.customers;

INSERT INTO DW_Northwind.Employees (EmployeeID, FirstName, LastName, Reports)
SELECT id, first_name, last_name, NULL
FROM northwind.employees;

INSERT INTO DW_Northwind.Time (`Date`, Year, Month, Day)
SELECT DISTINCT DATE(order_date), YEAR(order_date), MONTH(order_date), DAY(order_date)
FROM northwind.orders
WHERE order_date IS NOT NULL;

INSERT INTO DW_Northwind.Suppliers (SupplierID, CompanyName, Country)
SELECT id, company, IFNULL(country_region, 'N/A')
FROM northwind.suppliers;


---------------------------------------------------------------------------------------------------------------------------------------



INSERT INTO DW_Northwind.Orders (
    ProductID, CustomerID, EmployeeID, SupplierID, TimeID, Price, Amount
)
SELECT
    proDW.ProductID,
    cusDW.CustomerID,
    empDW.EmployeeID,
    supDW.SupplierID,
    timDW.ID,
    ordDetH.unit_price,
    ordDetH.quantity
FROM northwind.products proH
INNER JOIN northwind.order_details ordDetH 
    ON proH.id = ordDetH.product_id
INNER JOIN northwind.orders ordH
    ON ordDetH.order_id = ordH.id
INNER JOIN northwind.customers cusH
    ON cusH.id = ordH.customer_id
INNER JOIN northwind.employees empH
    ON empH.id = ordH.employee_id
INNER JOIN northwind.suppliers supH
    ON supH.id = CAST(SUBSTRING_INDEX(proH.supplier_ids, ';', 1) AS UNSIGNED)

INNER JOIN DW_Northwind.Products proDW
    ON proDW.ProductName = proH.product_name

INNER JOIN DW_Northwind.Customers cusDW
    ON cusDW.CompanyName = cusH.company

INNER JOIN DW_Northwind.Employees empDW
    ON empDW.LastName = empH.last_name

INNER JOIN DW_Northwind.Time timDW
    ON timDW.Date = DATE(ordH.order_date)

INNER JOIN DW_Northwind.Suppliers supDW
    ON supDW.SupplierID = supH.id;



----------------------------------------------------------------------------------------
  
  SELECT 'Products'  AS Tabla, COUNT(*) AS Total FROM DW_Northwind.Products
UNION ALL SELECT 'Customers', COUNT(*) FROM DW_Northwind.Customers
UNION ALL SELECT 'Employees', COUNT(*) FROM DW_Northwind.Employees
UNION ALL SELECT 'Suppliers', COUNT(*) FROM DW_Northwind.Suppliers
UNION ALL SELECT 'Time',      COUNT(*) FROM DW_Northwind.Time
UNION ALL SELECT 'Orders',    COUNT(*) FROM DW_Northwind.Orders;
