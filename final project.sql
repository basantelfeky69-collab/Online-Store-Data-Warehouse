/* step1*/

create database MiniStoreSource

use MiniStoreSource

create table Customers
(CustomerID INT Primary Key,
CustomerName NVARCHAR(100),
City NVARCHAR(50))

create table Products
(ProductID	INT Primary Key,
ProductName	NVARCHAR(100),
Category	NVARCHAR(50),
Price	DECIMAL(10,2))

create table Orders
(OrderID	INT Primary Key,
  CustomerID	INT,
  OrderDate	DATE,
  OrderStatus	NVARCHAR(20))


create table OrderItems
(OrderItemID	INT Primary Key,
OrderID	INT,
ProductID	INT,
Quantity	INT,
UnitPrice	DECIMAL(10,2))

alter table Orders 
add constraint fk_order 
foreign key (CustomerID)
references Customers(CustomerID);

alter table OrderItems 
add constraint fk_first 
foreign key (OrderID)
references Orders(OrderID)

alter table OrderItems 
add constraint fk_second 
foreign key (ProductID)
references Products(ProductID)


insert into Customers
(CustomerID, CustomerName, City)
values 
(1,'Ahmed','Cairo'),
(2,'Majed','Mansoura'),
(3,'Mona','Tanta'),
(4,'Ali','Alex'),
(5,'Mariam','Aswan')

insert into Products
(ProductID, ProductName,Category,Price)
values 
(1,'Laptop','Electro',24000),
(2,'Iphone','Electro',50000),
(3, 'Mouse','Electro', 450),
(4,'Office Chair','Furn',500),
(5,'Desk Lamp','Furn',50)


insert into Orders
(OrderID,CustomerID,OrderDate,OrderStatus)
values 
(1,3, '2026-10-10','completed'),
(2,4,'2026-9-13','cancelled'),
(3,1,'2025-8-20','completed'),
(4,4,'2024-2-14','completed'),
(5,2,'2026-4-3','cancelled'),
(6,5,'2025-11-22','completed'),
(7,3,'2024-5-11','completed'),
(8,1,'2023-10-20','cancelled')

update Orders
set CustomerID=1 
where OrderID=6


insert into OrderItems
(OrderItemID,OrderID,ProductID,Quantity,UnitPrice)
values 
(1,8,5,3,30),
(2,7,1,5,10),
(3,5,3,10,20),
(4,8,4,6,10),
(5,3,2,7,15),
(6,2,3,1,5),
(7,1,1,4,3),
(8,4,5,6,2),
(9,6,2,7,25),
(10,1,3,9,15),
(11,2,1,8,10),
(12,7,4,2,5)

select * from Customers
select * from Products

select * from OrderItems
select * from Orders

/*step2*/
select CustomerName,City from Customers
/*2*/
select O.OrderID , O.OrderDate,C.CustomerName 
from Orders as O
inner join Customers as C
on O.CustomerID=C.CustomerID
/*3*/
select  O.OrderID ,sum(OI.Quantity *OI.UnitPrice) AS sales_amount
from OrderItems as OI
inner join Orders as O
on OI.OrderID=O.OrderID
where O.OrderStatus='completed'
group by O.OrderID
/*4*/
select  P.ProductName,sum(OI.Quantity * OI.UnitPrice) AS total_sales 
from OrderItems AS OI
inner join Products AS P
on P.ProductID=OI.ProductID
Inner join Orders as O
on O.OrderID=OI.OrderID
where O.OrderStatus='completed'
group by P.ProductName
/*5*/
select C.CustomerName , sum(OI.Quantity *OI.UnitPrice) AS total_sales
from OrderItems AS OI
inner join Orders AS O
on O.OrderID= OI.OrderID
inner join Customers AS C
on C.CustomerID=O.CustomerID
where O.OrderStatus='completed'
group by C.CustomerName
/*6*/
select  top 1 P.ProductName,sum(OI.Quantity * OI.UnitPrice) AS total_sales 
from OrderItems AS OI
inner join Products AS P
on P.ProductID=OI.ProductID
inner join Orders as O
on OI.OrderID=O.OrderID
where O.OrderStatus='completed'
group by P.ProductName
order by total_sales desc
/*7*/
select OrderStatus ,count( OrderID) AS number_of_orders
from Orders
group by OrderStatus


/* step3*/
create database MiniStoreDW
use MiniStoreDW

TRUNCATE TABLE DimDate;

CREATE TABLE DimCustomer
(
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    CustomerName NVARCHAR(100),
    City NVARCHAR(50)
);

create table DimDate
(
   DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL,
    [Year] INT,
    [Month] INT,
    MonthName NVARCHAR(30)
    );

create table DimProduct 
(
 ProductKey  INT Primary Key Identity(1,1),
 ProductID  INT,
 ProductName  NVARCHAR(100),
 Category NVARCHAR(50)
 )



create table FactSales
(
   SalesKey INT Primary Key Identity,
   OrderItemID  INT,
   OrderID  INT,
   DateKey  INT,
   CustomerKey  INT,
   ProductKey  INT,
   Quantity INT,
   UnitPrice  DECIMAL(10,2),
   SalesAmount DECIMAL(12,2)
   )
  
alter table FactSales
add constraint fk_1
foreign key (DateKey)
references DimDate(DateKey) 

alter table FactSales
add constraint fk_2
foreign key (CustomerKey)
references DimCustomer(CustomerKey)

alter table FactSales 
add constraint fk3
foreign key (ProductKey)
references DimProduct(ProductKey)


INSERT INTO dbo.DimCustomer
    (CustomerID, CustomerName, City)
SELECT
    sc.CustomerID,
    sc.CustomerName,
    sc.City
FROM MiniStoreSource.dbo.Customers as sc;

INSERT INTO dbo.DimProduct
    (ProductID, ProductName, Category)
SELECT
    ProductID,
    ProductName,
    Category
FROM MiniStoreSource.dbo.Products;




SELECT * FROM MiniStoreDW.dbo.DimCustomer;

Select * from FactSales

/* DWH Quries*/
/*1*/
SELECT 
    SUM(SalesAmount) AS TotalCompletedSalesRevenue
FROM FactSales;
/*2*/
SELECT 
    p.ProductName,
    SUM(f.SalesAmount) AS TotalSalesAmount
FROM FactSales f
JOIN DimProduct p ON f.ProductKey = p.ProductKey
GROUP BY p.ProductName
ORDER BY TotalSalesAmount DESC;
/*3*/
SELECT 
    C.CustomerName,
    SUM(f.SalesAmount) AS TotalSalesAmount
FROM FactSales f
JOIN DimCustomer C ON f.CustomerKey = C.CustomerKey
GROUP BY C.CustomerName
ORDER BY TotalSalesAmount DESC;
/*4*/
SELECT 
    C.City,
    SUM(f.SalesAmount) AS TotalSalesAmount
FROM FactSales f
JOIN DimCustomer C ON f.CustomerKey = C.CustomerKey
GROUP BY C.City
ORDER BY TotalSalesAmount DESC;
select * from DimDate
/*5*/
SELECT 
    D.MonthName,
    SUM(f.SalesAmount) AS TotalSalesAmount
FROM FactSales f
JOIN DimDate D ON f.DateKey = D.DateKey 
GROUP BY D.MonthName
ORDER BY TotalSalesAmount DESC;
/*6*/
SELECT  TOP 1
    p.ProductName,
    SUM(f.SalesAmount) AS TotalSalesAmount
FROM FactSales f
JOIN DimProduct p ON f.ProductKey = p.ProductKey
GROUP BY p.ProductName
ORDER BY TotalSalesAmount DESC;











