-- khong ton tai 2 cau Proc trong cung 1 file sql
-- Tạo 1 PROC truy xuất doanh số của từng sản phẩm.
CREATE PROC dbo.getProductPerformance AS
BEGIN 
    SELECT
        Product.ProductID,
        Product.Name ProductName,
        SUM(LineTotal) TotalRevenue,
        SUM(OrderQty) TotalQuantity
    FROM Production.Product
    LEFT JOIN Sales.SalesOrderDetail AS SOD
        ON Product.ProductID = SOD.ProductID
    GROUP BY
        Product.ProductID,
        Product.Name
END;

EXEC dbo.getProductPerformance
