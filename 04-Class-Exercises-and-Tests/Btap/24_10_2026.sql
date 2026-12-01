-- Với kết quả của Subquery trả ra: 

-- + 1 giá trị hoặc 1 cột duy nhất: subquery có thể được dùng ở WHERE

-- + Nhiều cột (bảng): SELECT, FROM 

-- Bài tập: -- Lấy danh sách các khách hàng đã từng mua hàng trong năm 2013, và lấy thêm số lượng đơn hàng, 
		--	số chi tiêu của từng khách hàng trong năm 2013.

SELECT
    CustomerID,
    PersonID,
    (SELECT COUNT(SalesOrderID)
     FROM Sales.SalesOrderHeader
     WHERE SalesOrderHeader.CustomerID = Customer.CustomerID) AS CountOrder,
    (SELECT SUM(TotalDue)
     FROM Sales.SalesOrderHeader
     WHERE SalesOrderHeader.CustomerID = Customer.CustomerID) AS TotalConsuming
FROM Sales.Customer
WHERE CustomerID IN (
    SELECT CustomerID
    FROM Sales.SalesOrderHeader
    WHERE YEAR(OrderDate) = 2013
)

-- UNION: remove duplicate sau khi ghép bảng lại.
-- UNION ALL: Giữ nguyên kết quả sau khi ghép bảng.
-- Điều kiện để UNION: Số lượng cột giống nhau, thứ tự cột giống nhau, kiểu dữ liệu giống nhau(Không nhất thiết tên phải giống nhau)


-- Viết truy vấn trả ra kết quả các đơn hàng mua offline và mã khách hàng chia hết cho 3
select SalesOrderID, OrderDate,CustomerID, OnlineOrderFlag
from [Sales].[SalesOrderHeader]
where OnlineOrderFlag = 0

UNION

SELECT
    SalesOrderID,
    OrderDate,
    CustomerID,
    OnlineOrderFlag
FROM Sales.SalesOrderHeader
WHERE CustomerID % 3 = 0

-- LEFT JOIN 
-- -- Ghép 2 bảng SalesOrderDetail và SalesOrderHeader(LEFT-JOIN: Dễ bị duplicate) , gồm các thông tin về đơn hàng và sản phẩm.
select de.SalesOrderDetailID, He.SalesOrderID
from sales.SalesOrderDetail de
JOIN Sales.SalesOrderHeader He on de.SalesOrderID = He.SalesOrderID



