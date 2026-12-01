USE AdventureWorks2025;
GO

SET NOCOUNT ON;
GO

-- Kỳ đề bài yêu cầu. AdventureWorks2025 trên máy có đơn từ 2022-05-30 đến 2025-06-29.
DECLARE @SalesYear int = 2013;
DECLARE @SalesStart date = DATEFROMPARTS(@SalesYear, 1, 1);
DECLARE @NextSalesYear date = DATEFROMPARTS(@SalesYear + 1, 1, 1);
DECLARE @EmployeeAsOf date = '20151231';

-- CASE STUDY 1 - Q1
-- Tổng doanh thu tiền hàng (SubTotal) theo vùng; vẫn hiện vùng không có giao dịch.
SELECT
    ST.TerritoryID,
    ST.Name AS TerritoryName,
    CAST(COALESCE(SUM(SOH.SubTotal), 0) AS decimal(20,2)) AS TotalRevenue
FROM Sales.SalesTerritory AS ST
LEFT JOIN Sales.SalesOrderHeader AS SOH
    ON SOH.TerritoryID = ST.TerritoryID
   AND SOH.Status = 5
   AND SOH.OrderDate >= @SalesStart
   AND SOH.OrderDate < @NextSalesYear
GROUP BY ST.TerritoryID, ST.Name
ORDER BY ST.TerritoryID;

-- CASE STUDY 1 - Q2.1
-- Top 5 sản phẩm theo LineTotal, chỉ tính đơn đã giao trong kỳ.
SELECT TOP (5)
    P.ProductID,
    P.Name AS ProductName,
    CAST(SUM(SOD.LineTotal) AS decimal(20,2)) AS Revenue
FROM Sales.SalesOrderHeader AS SOH
INNER JOIN Sales.SalesOrderDetail AS SOD
    ON SOD.SalesOrderID = SOH.SalesOrderID
INNER JOIN Production.Product AS P
    ON P.ProductID = SOD.ProductID
WHERE SOH.Status = 5
  AND SOH.OrderDate >= @SalesStart
  AND SOH.OrderDate < @NextSalesYear
GROUP BY P.ProductID, P.Name
ORDER BY SUM(SOD.LineTotal) DESC, P.ProductID;

-- CASE STUDY 1 - Q2.2
-- Tính tỷ lệ doanh thu từng subcategory và lấy các nhóm tới mức vượt khoảng 70%.
;WITH SubcategoryRevenue AS (
    SELECT
        PS.ProductSubcategoryID,
        PS.Name AS ProductSubcategory,
        SUM(SOD.LineTotal) AS Revenue
    FROM Sales.SalesOrderHeader AS SOH
    INNER JOIN Sales.SalesOrderDetail AS SOD
        ON SOD.SalesOrderID = SOH.SalesOrderID
    INNER JOIN Production.Product AS P
        ON P.ProductID = SOD.ProductID
    INNER JOIN Production.ProductSubcategory AS PS
        ON PS.ProductSubcategoryID = P.ProductSubcategoryID
    WHERE SOH.Status = 5
      AND SOH.OrderDate >= @SalesStart
      AND SOH.OrderDate < @NextSalesYear
    GROUP BY PS.ProductSubcategoryID, PS.Name
), SubcategoryShares AS (
    SELECT
        SR.ProductSubcategoryID,
        SR.ProductSubcategory,
        SR.Revenue,
        SUM(SR.Revenue) OVER () AS TotalRevenue,
        100.0 * SR.Revenue / NULLIF(SUM(SR.Revenue) OVER (), 0) AS RevenueSharePct,
        SUM(SR.Revenue) OVER (
            ORDER BY SR.Revenue DESC, SR.ProductSubcategoryID
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS CumulativeRevenue
    FROM SubcategoryRevenue AS SR
), CumulativeShares AS (
    SELECT
        SS.ProductSubcategoryID,
        SS.ProductSubcategory,
        SS.Revenue,
        SS.TotalRevenue,
        SS.RevenueSharePct,
        SS.CumulativeRevenue,
        100.0 * SS.CumulativeRevenue / NULLIF(SS.TotalRevenue, 0) AS CumulativeSharePct
    FROM SubcategoryShares AS SS
)
SELECT
    CS.ProductSubcategoryID,
    CS.ProductSubcategory,
    CAST(CS.Revenue AS decimal(20,2)) AS Revenue,
    CAST(CS.RevenueSharePct AS decimal(9,2)) AS RevenueSharePct,
    CAST(CS.CumulativeSharePct AS decimal(9,2)) AS CumulativeSharePct
FROM CumulativeShares AS CS
-- Chọn các nhóm trước ngưỡng và cả nhóm làm tỷ lệ cộng dồn vượt 70%.
WHERE CS.CumulativeRevenue - CS.Revenue < 0.70 * CS.TotalRevenue
ORDER BY CS.Revenue DESC, CS.ProductSubcategoryID;

-- CASE STUDY 1 - Q3
-- Người chi tiêu nhiều nhất trong mỗi tháng; chi tiêu dùng TotalDue (gồm thuế, phí).
;WITH MonthlyCustomerSpend AS (
    SELECT
        DATEFROMPARTS(YEAR(SOH.OrderDate), MONTH(SOH.OrderDate), 1) AS MonthStart,
        SOH.CustomerID,
        SUM(SOH.TotalDue) AS TotalSpend
    FROM Sales.SalesOrderHeader AS SOH
    WHERE SOH.Status = 5
      AND SOH.OrderDate >= @SalesStart
      AND SOH.OrderDate < @NextSalesYear
    GROUP BY
        DATEFROMPARTS(YEAR(SOH.OrderDate), MONTH(SOH.OrderDate), 1),
        SOH.CustomerID
), RankedMonthlySpend AS (
    SELECT
        MCS.MonthStart,
        MCS.CustomerID,
        MCS.TotalSpend,
        RANK() OVER (
            PARTITION BY MCS.MonthStart
            ORDER BY MCS.TotalSpend DESC
        ) AS SpendRank
    FROM MonthlyCustomerSpend AS MCS
)
SELECT
    RMS.MonthStart,
    RMS.CustomerID,
    CAST(RMS.TotalSpend AS decimal(20,2)) AS TotalSpend
FROM RankedMonthlySpend AS RMS
WHERE RMS.SpendRank = 1
ORDER BY RMS.MonthStart, RMS.CustomerID;

-- CASE STUDY 1 - Q4
-- Tháng có doanh thu tiền hàng cao nhất và thấp nhất; giữ các trường hợp đồng hạng.
;WITH MonthlyRevenue AS (
    SELECT
        DATEFROMPARTS(YEAR(SOH.OrderDate), MONTH(SOH.OrderDate), 1) AS MonthStart,
        SUM(SOH.SubTotal) AS Revenue
    FROM Sales.SalesOrderHeader AS SOH
    WHERE SOH.Status = 5
      AND SOH.OrderDate >= @SalesStart
      AND SOH.OrderDate < @NextSalesYear
    GROUP BY DATEFROMPARTS(YEAR(SOH.OrderDate), MONTH(SOH.OrderDate), 1)
), RankedMonths AS (
    SELECT
        MR.MonthStart,
        MR.Revenue,
        DENSE_RANK() OVER (ORDER BY MR.Revenue DESC) AS HighestRevenueRank,
        DENSE_RANK() OVER (ORDER BY MR.Revenue ASC) AS LowestRevenueRank
    FROM MonthlyRevenue AS MR
)
SELECT
    RM.MonthStart,
    CASE
        WHEN RM.HighestRevenueRank = 1 AND RM.LowestRevenueRank = 1 THEN N'Cao nhất và thấp nhất'
        WHEN RM.HighestRevenueRank = 1 THEN N'Cao nhất'
        ELSE N'Thấp nhất'
    END AS RevenuePosition,
    CAST(RM.Revenue AS decimal(20,2)) AS Revenue
FROM RankedMonths AS RM
WHERE RM.HighestRevenueRank = 1
   OR RM.LowestRevenueRank = 1
ORDER BY RM.MonthStart;

-- CASE STUDY 1 - Q5
-- Tỷ trọng và thứ hạng doanh thu từng nhân viên bán hàng.
-- Khi tổng doanh thu bằng 0, tỷ trọng và thứ hạng không xác định nên trả NULL.
;WITH SalesPersonRevenue AS (
    SELECT
        SP.BusinessEntityID AS SalesPersonID,
        CONCAT_WS(N' ', PP.FirstName, PP.MiddleName, PP.LastName) AS SalesPersonName,
        COALESCE(SUM(SOH.SubTotal), 0) AS Revenue
    FROM Sales.SalesPerson AS SP
    INNER JOIN Person.Person AS PP
        ON PP.BusinessEntityID = SP.BusinessEntityID
    LEFT JOIN Sales.SalesOrderHeader AS SOH
        ON SOH.SalesPersonID = SP.BusinessEntityID
       AND SOH.Status = 5
       AND SOH.OrderDate >= @SalesStart
       AND SOH.OrderDate < @NextSalesYear
    GROUP BY SP.BusinessEntityID, PP.FirstName, PP.MiddleName, PP.LastName
), SalesPersonStats AS (
    SELECT
        SPR.SalesPersonID,
        SPR.SalesPersonName,
        SPR.Revenue,
        SUM(SPR.Revenue) OVER () AS TotalSalesPersonRevenue,
        DENSE_RANK() OVER (ORDER BY SPR.Revenue DESC) AS RevenueRank
    FROM SalesPersonRevenue AS SPR
)
SELECT
    SPS.SalesPersonID,
    SPS.SalesPersonName,
    CAST(SPS.Revenue AS decimal(20,2)) AS Revenue,
    CAST(100.0 * SPS.Revenue / NULLIF(SPS.TotalSalesPersonRevenue, 0) AS decimal(9,2)) AS RevenueSharePct,
    CASE WHEN SPS.TotalSalesPersonRevenue = 0 THEN NULL ELSE SPS.RevenueRank END AS RevenueRank
FROM SalesPersonStats AS SPS
ORDER BY SPS.Revenue DESC, SPS.SalesPersonID;

-- CASE STUDY 2 - Q1
-- Đếm nhân viên hiện tại theo phòng ban và xếp hạng tăng dần để thấy phòng ít người nhất.
;WITH CurrentDepartmentCounts AS (
    SELECT
        D.DepartmentID,
        D.Name AS DepartmentName,
        COUNT(DISTINCT E.BusinessEntityID) AS EmployeeCount
    FROM HumanResources.Department AS D
    LEFT JOIN HumanResources.EmployeeDepartmentHistory AS EDH
        ON EDH.DepartmentID = D.DepartmentID
       AND EDH.EndDate IS NULL
    LEFT JOIN HumanResources.Employee AS E
        ON E.BusinessEntityID = EDH.BusinessEntityID
       AND E.CurrentFlag = 1
    GROUP BY D.DepartmentID, D.Name
)
SELECT
    CDC.DepartmentID,
    CDC.DepartmentName,
    CDC.EmployeeCount,
    DENSE_RANK() OVER (ORDER BY CDC.EmployeeCount ASC) AS FewestEmployeeRank
FROM CurrentDepartmentCounts AS CDC
ORDER BY CDC.EmployeeCount ASC, CDC.DepartmentID;

-- CASE STUDY 2 - Q2
-- Xét phòng ban có hiệu lực vào 2015-12-31; tính số năm thâm niên tròn tại ngày đó.
;WITH EmployeesByDepartment AS (
    SELECT
        EDH.DepartmentID,
        D.Name AS DepartmentName,
        E.BusinessEntityID AS EmployeeID,
        CONCAT_WS(N' ', PP.FirstName, PP.MiddleName, PP.LastName) AS EmployeeName,
        E.JobTitle,
        E.HireDate,
        DATEDIFF(YEAR, E.HireDate, @EmployeeAsOf)
          - CASE
                WHEN DATEADD(YEAR, DATEDIFF(YEAR, E.HireDate, @EmployeeAsOf), E.HireDate) > @EmployeeAsOf THEN 1
                ELSE 0
            END AS TenureYears
    FROM HumanResources.EmployeeDepartmentHistory AS EDH
    INNER JOIN HumanResources.Department AS D
        ON D.DepartmentID = EDH.DepartmentID
    INNER JOIN HumanResources.Employee AS E
        ON E.BusinessEntityID = EDH.BusinessEntityID
    INNER JOIN Person.Person AS PP
        ON PP.BusinessEntityID = E.BusinessEntityID
    WHERE EDH.StartDate <= @EmployeeAsOf
      AND (EDH.EndDate IS NULL OR EDH.EndDate > @EmployeeAsOf)
      AND E.HireDate <= @EmployeeAsOf
), RankedDepartmentTenure AS (
    SELECT
        EBD.DepartmentID,
        EBD.DepartmentName,
        EBD.EmployeeID,
        EBD.EmployeeName,
        EBD.JobTitle,
        EBD.HireDate,
        EBD.TenureYears,
        ROW_NUMBER() OVER (
            PARTITION BY EBD.DepartmentID
            ORDER BY EBD.TenureYears DESC, EBD.HireDate ASC, EBD.EmployeeID ASC
        ) AS DepartmentTenureRank
    FROM EmployeesByDepartment AS EBD
)
SELECT
    RDT.DepartmentName,
    RDT.DepartmentID,
    RDT.EmployeeID,
    RDT.EmployeeName,
    RDT.JobTitle,
    RDT.HireDate,
    RDT.TenureYears
FROM RankedDepartmentTenure AS RDT
WHERE RDT.DepartmentTenureRank <= 5
ORDER BY RDT.DepartmentID, RDT.DepartmentTenureRank;

-- CASE STUDY 2 - Q3
-- Tìm mọi chức danh đồng hạng có số nhân viên nhiều nhất hoặc ít nhất.
;WITH JobTitleCounts AS (
    SELECT
        E.JobTitle,
        COUNT(*) AS EmployeeCount
    FROM HumanResources.Employee AS E
    WHERE E.CurrentFlag = 1
    GROUP BY E.JobTitle
), RankedJobTitles AS (
    SELECT
        JTC.JobTitle,
        JTC.EmployeeCount,
        DENSE_RANK() OVER (ORDER BY JTC.EmployeeCount DESC) AS MostEmployeeRank,
        DENSE_RANK() OVER (ORDER BY JTC.EmployeeCount ASC) AS FewestEmployeeRank
    FROM JobTitleCounts AS JTC
)
SELECT
    RJT.JobTitle,
    RJT.EmployeeCount,
    CASE
        WHEN RJT.MostEmployeeRank = 1 AND RJT.FewestEmployeeRank = 1 THEN N'Nhiều nhất và ít nhất'
        WHEN RJT.MostEmployeeRank = 1 THEN N'Nhiều nhất'
        ELSE N'Ít nhất'
    END AS ResultType
FROM RankedJobTitles AS RJT
WHERE RJT.MostEmployeeRank = 1
   OR RJT.FewestEmployeeRank = 1
ORDER BY RJT.EmployeeCount DESC, RJT.JobTitle;
