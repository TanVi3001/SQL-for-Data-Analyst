

-- SalesOrderHeader: Lưu thông tin tổng quan của đơn hàng như mã đơn hàng, ngày đặt hàng, khách hàng, tổng tiền và trạng thái đơn hàng.

-- SalesOrderDetail: Lưu thông tin chi tiết các sản phẩm trong từng đơn hàng như mã sản phẩm, số lượng, đơn giá và thành tiền.

-- -- Lấy danh sách các khách hàng (CustomerID, PersonId) có mua hàng trong 6 tháng cuối năm 2025
select customerid, personid
from [Sales].[Customer]
where customerid in (
				select customerid
				from  [sales].SalesOrderHeader
				where orderdate between '2024-07-01' and '2025-12-31'		
)

-- -- Lọc danh sách các giao dịch với sản phẩm có chữ Bike trong tên
select 
    SalesOrderID,

    SalesOrderDetailID,

    d.ProductID,

    LineTotal
from [sales].SalesOrderDetail d
join production.Product p on p.productID = d.productID
where p.Name LIKE '%Bike%'


SELECT
    SalesOrderID,

    SalesOrderDetailID,

    ProductID,

    LineTotal

FROM Sales.SalesOrderDetail

WHERE ProductID IN (

    SELECT ProductID

    FROM Production.Product

    WHERE Name LIKE '%Bike%'

)
---------------------------
-- Tính tổng và trung bình các giao dịch có OrderDate là ngày cuối cùng của tháng. EOMONTH

select SUM(TotalDue) AS TongGdich, AVG(TotalDue) AS TbinhGiaoDich
from [Sales].[SalesOrderHeader]
where OrderDate = EOMONTH(OrderDate)

-- ========================================================================================================= -- 
-- Tính tổng doanh số các sản phẩm còn bán trong 6 tháng đầu năm 2014 (Sản phẩm còn bán là có cột SellStartDate ko có giá trị)
Select SUM(lineTotal) AS TongDoanhThu
from  [sales].SalesOrderDetail
Where productId IN (
        select ProductID
        from production.product
        where SellStartDate is NULL
)
AND SalesOrderID IN (
    select SalesOrderId
    from [sales].SalesOrderHeader
    where CAST(OrderDate AS Date) BETWEEN '2014-01-01' AND '2014-06-30'
);

