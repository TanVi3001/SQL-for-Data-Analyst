WITH join_product AS (
    SELECT
        SOD.SalesOrderID,
        SOD.SalesOrderDetailID,
        SOD.ProductID,
        P.Name AS ProductName,
        P.ProductSubcategoryID,
        SOD.LineTotal
    FROM Sales.SalesOrderDetail AS SOD
    LEFT JOIN Production.Product AS P
        ON SOD.ProductID = P.ProductID
)
, join_productsubcategory AS 
(
    SELECT 
        jp.*,
        PS.Name AS ProductSubcategoryName,
        PS.ProductCategoryID
    FROM join_product AS jp
    LEFT JOIN Production.ProductSubcategory AS PS
       ON jp.ProductSubcategoryID = PS.ProductSubcategoryID

)
, join_full_product AS
(
    SELECT
        jps.*,
        PC.Name AS ProductCategoryName
    FROM join_productsubcategory AS jps
    LEFT JOIN Production.ProductCategory AS PC
        ON jps.ProductCategoryID = PC.ProductCategoryID
)
SELECT * FROM join_full_product
-- Phải có tư duy về góc nhìn bài toán, tức là nhìn vào request thì phải phân tích xem câu hỏi đó hướng giải quyết là như thế nào?? 
-- Phỏng vấn:   + Hiểu được dataset và các khái niệm cơ bản, đánh đố để tìm hiểu sự tư duy của từng người.
--              + Đưa ra casestudy để vận dụng các function có sẵn để giải quyết các vấn đề 
-- 1 câu phỏng vấn phổ biến: Tìm những khách hàng mua 2 đơn hàng liên tiếp nhau

WITH cte AS
(SELECT
    SOH1.CustomerID,
    SOH1.SalesOrderID AS OrderIDN,
    SOH2.SalesOrderID AS OrderIDN1
FROM Sales.SalesOrderHeader AS SOH1
LEFT JOIN Sales.SalesOrderHeader AS SOH2
    ON SOH1.CustomerID = SOH2.CustomerID
    AND SOH2.SalesOrderID - SOH1.SalesOrderID = 1
    )
SELECT *
FROM cte 
WHERE OrderIDN1 IS NOT NULL


-- Liên tiếp: >=2 đơn trong cùng 1 ngày. Tìm những khách hàng có mua nhiều hơn 2 đơn hàng trong cùng 1 ngày.
SELECT 
    CustomerID,
    CAST(OrderDate AS DATE) AS OrderDate,
    COUNT(SalesOrderID) AS CountOrder
FROM Sales.SalesOrderHeader
GROUP BY
    CustomerID,
    CAST(OrderDate AS DATE)
HAVING COUNT(SalesOrderID) >= 2


-- Giả sử giữa bảng DIM Customer và Fact Sales có chênh lệch về thông tin (lệch CustomerID), Hãy tìm các CustomerID bị chênh lệch thông tin.
WITH listing_sales_customer AS (
    SELECT DISTINCT CustomerID, 'Fact Customer' AS Status
    FROM Sales.SalesOrderHeader
)
, dim_customer AS (
    SELECT
        CustomerID,
        'Dim Customer' AS Status
    FROM Sales.Customer
)
SELECT
    listing_sales_customer.CustomerID AS FactCustomerID,
    dim_customer.CustomerID AS DimCustomerID,
    listing_sales_customer.[Status] AS FactStatus,
    dim_customer.[Status] AS DimStatus
FROM listing_sales_customer
FULL JOIN dim_customer
    ON listing_sales_customer.CustomerID = dim_customer.CustomerID
WHERE listing_sales_customer.[Status] IS NULL 
OR dim_customer.[Status] IS NULL

-- Tìm những khách hàng mua hàng 2 ngày liên tiếp nhau.
WITH customer_sales_date AS
(SELECT DISTINCT CustomerID, CAST(OrderDate AS Date) AS OrderDate
FROM Sales.SalesOrderHeader)
SELECT
    DATE1.CustomerID,
    DATE1.OrderDate AS OrderDate1,
    DATE2.OrderDate AS OrderDate2
FROM customer_sales_date AS DATE1
LEFT JOIN customer_sales_date AS DATE2
    ON DATE1.CustomerID = DATE2.CustomerID
    AND DATEDIFF(DAY, DATE1.OrderDate, DATE2.OrderDate) = 1
WHERE DATE2.OrderDate IS NOT NULL

-- Tìm những nhân viên chuyển phòng ban. (EmployeeDepartmentHistory)
WITH transfered_employee AS
(SELECT 
    BusinessEntityID,
    DepartmentID,
    EndDate
FROM HumanResources.EmployeeDepartmentHistory
WHERE EndDate IS NOT NULL)
SELECT
    EDH.BusinessEntityID,
    EDH.DepartmentID AS CurrentDepartment,
    EDH.StartDate AS CurrentStartDate,
    transfered_employee.DepartmentID AS PreviousDepartment,
    transfered_employee.EndDate AS PreviousEndDate
FROM HumanResources.EmployeeDepartmentHistory AS EDH
INNER JOIN transfered_employee 
    ON EDH.BusinessEntityID = transfered_employee.BusinessEntityID
WHERE EDH.EndDate IS NULL
AND transfered_employee.EndDate < EDH.StartDate

-- BÀI HỌC MỚI: KHÓ VÀ CHƯA CÓ HỌC CŨNG NHƯ LÀ CHƯA CÓ THỰC HÀNH NHIỀU --
-- Tính tổng doanh số của từng ngàng hàng, và tỷ trọng doanh số ngành hàng phụ / ngành hàng.
WITH detail AS 
(
    SELECT 
        SOD.SalesOrderDetailID,
        SOD.LineTotal,
        PS.Name AS ProductSubCategoryName,
        PC.Name AS ProductCategoryName
    FROM Sales.SalesOrderDetail AS SOD
    LEFT JOIN Production.Product AS P
        ON SOD.ProductID = P.ProductID
    LEFT JOIN Production.ProductSubcategory AS PS
        ON P.ProductSubcategoryID = PS.ProductSubcategoryID
    LEFT JOIN Production.ProductCategory AS PC
        ON PS.ProductCategoryID = PC.ProductCategoryID
)
,agg AS
(
    SELECT 
        ProductSubCategoryName,
        ProductCategoryName,
        SUM(LineTotal) TotalRevenue
    FROM detail
    GROUP BY
        ProductSubCategoryName,
        ProductCategoryName
)
,cte AS 
(
    SELECT
        ProductSubCategoryName,
        ProductCategoryName,
        TotalRevenue,
        SUM(TotalRevenue) OVER (PARTITION BY ProductCategoryName) TotalRevenueByCat
    FROM agg
)
SELECT *,
    TotalRevenue / TotalRevenueByCat As Ratio
FROM cte



-- -- Tính doanh số cộng dồn, sắp xếp theo TotalRevenue

WITH detail AS 
(
    SELECT 
        SOD.SalesOrderDetailID,
        SOD.LineTotal,
        PS.Name AS ProductSubCategoryName,
        PC.Name AS ProductCategoryName
    FROM Sales.SalesOrderDetail AS SOD
    LEFT JOIN Production.Product AS P
        ON SOD.ProductID = P.ProductID
    LEFT JOIN Production.ProductSubcategory AS PS
        ON P.ProductSubcategoryID = PS.ProductSubcategoryID
    LEFT JOIN Production.ProductCategory AS PC
        ON PS.ProductCategoryID = PC.ProductCategoryID
)
,agg AS
(
    SELECT 
        ProductSubCategoryName,
        ProductCategoryName,
        SUM(LineTotal) TotalRevenue
    FROM detail
    GROUP BY
        ProductSubCategoryName,
        ProductCategoryName
)
-- FUNC() OVER (PARTITION BY ... ORDER BY)
,cte AS
(SELECT
    ProductSubCategoryName,
    ProductCategoryName,
    TotalRevenue,
    SUM(TotalRevenue) OVER (PARTITION BY ProductCategoryName ORDER BY TotalRevenue DESC) AccumRevenue,
    SUM(TotalRevenue) OVER (PARTITION BY ProductCategoryName) TotalRevenueByCate
FROM agg)
SELECT *,
    TotalRevenue / TotalRevenueByCate AS Ratio
    AccumRevenue / TotalRevenueByCate AS AccumRatio
FROM cte

-- Có PARTITION BY / Ko có ORDER BY => Tính theo từng windows
-- Có ORDER BY => Tính theo từng dòng đc sắp xếp trong ORDER BY
-- Ko PARTITION BY => Tính toàn bảng như 1 window.