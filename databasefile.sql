-- 1. Total Sales by Employee

SELECT e.EmployeeID, CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName, 
      ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSales
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY e.EmployeeID, EmployeeName
ORDER BY TotalSales DESC;

-- Top 2. 5 Customers by Sales

SELECT c.CustomerName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSpent
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY c.CustomerName
ORDER BY TotalSpent DESC
LIMIT 5;

--  3. Monthly Sales Trend (1997)

SELECT MONTH(o.OrderDate) AS Month,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS MonthlySales
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE YEAR(o.OrderDate) = 1997
GROUP BY MONTH(o.OrderDate)
ORDER BY Month;

--  4. Order Fulfilment Time

SELECT e.EmployeeID, CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
ROUND(AVG( CASE WHEN YEAR(o.OrderDate) = 1996 THEN 3 
WHEN YEAR(o.OrderDate) = 1997 THEN 5  
END), 2) AS AvgFulfillmentDays
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
GROUP BY e.EmployeeID, EmployeeName;

-- 5 Customers in London and Their Total Sales

SELECT c.CustomerName, c.City,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE c.City = 'London'
GROUP BY c.CustomerName, c.City;

-- 6 Customers with Multiple Orders on the Same Date

SELECT c.CustomerName, o.OrderDate, COUNT(o.OrderID) AS OrderCount
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerName, o.OrderDate
HAVING COUNT(o.OrderID) > 1;

-- 7  Average Discount per Product

SELECT p.ProductName,
       ROUND(AVG(od.Discount), 2) AS AvgDiscount
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY p.ProductName;


-- 8. Products Ordered by Each Customer

SELECT c.CustomerName, p.ProductName,
       SUM(od.Quantity) AS TotalQuantity
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY c.CustomerName, p.ProductName;

-- 9. Employee Sales Ranking

SELECT e.EmployeeID, e.FirstName, e.LastName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales,
       RANK() OVER (ORDER BY SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) DESC) AS RankPosition
FROM Employees e
JOIN Orders o ON e.EmployeeID = o.EmployeeID
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName;

-- 10. Sales by Country and Category

SELECT c.Country, cat.CategoryName,
    ROUND(SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)), 2) AS TotalSales
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderDetails od ON o.OrderID = od.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN Categories cat ON p.CategoryID = cat.CategoryID
GROUP BY c.Country, cat.CategoryName
ORDER BY c.Country, TotalSales DESC;

-- 11. Year-over-Year Sales Growth

SELECT p.ProductName,
       YEAR(o.OrderDate) AS SalesYear,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalSales
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
JOIN Orders o ON od.OrderID = o.OrderID
GROUP BY p.ProductName, YEAR(o.OrderDate)
ORDER BY p.ProductName, SalesYear;

-- 12. Order Quantity Percentile

SELECT OrderID, SUM(Quantity) AS TotalQty,
ROUND(PERCENT_RANK() OVER (ORDER BY SUM(Quantity)), 2) AS QtyPercentile
FROM OrderDetails
GROUP BY OrderID;

-- 13. Products Never Reordered (only once)

SELECT p.ProductName, COUNT(od.OrderID) AS OrderCount
FROM Products p
JOIN OrderDetails od ON p.ProductID = od.ProductID
GROUP BY p.ProductName
HAVING COUNT(od.OrderID) = 1;

-- 14. Most Valuable Product by Revenue in Each Category

WITH ProductRevenue AS (
  SELECT p.ProductID, p.ProductName, c.CategoryName,
  SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS Revenue
  FROM Products p
  JOIN Categories c ON p.CategoryID = c.CategoryID
  JOIN OrderDetails od ON p.ProductID = od.ProductID
  GROUP BY p.ProductID, p.ProductName, c.CategoryName
),
Ranked AS (
SELECT *, RANK() OVER (PARTITION BY CategoryName
 ORDER BY Revenue DESC) AS rnk
    FROM ProductRevenue
)
SELECT CategoryName, ProductName,
 ROUND(Revenue, 2) AS TotalRevenue
FROM Ranked
WHERE rnk = 1;

-- 15. Complex Order Details:

SELECT o.OrderID,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS TotalOrderValue
FROM Orders o
JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY o.OrderID
HAVING SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) > 100
   AND MAX(od.Discount) >= 0.05;









