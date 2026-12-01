-- Bài 01 — Khám phá dữ liệu. Xem 10 dòng đầu của Product, SalesOrderHeader và SalesOrderDetail. 
-- Chọn cột nghiệp vụ, sắp xếp theo khóa chính; không lấy XML hoặc rowguid. Xác định bảng nào có một dòng mỗi đơn và bảng nào có nhiều dòng mỗi đơn.
-- Đầu tiên là bảng Product

-- SalesOrderDetail.LineTotal là tiền bán của từng sản phẩm trong đơn, đã tính số lượng và giảm giá.
-- SalesOrderHeader.SubTotal là tổng tiền hàng của cả đơn. Nếu JOIN sang sản phẩm rồi cộng SubTotal, 
-- toàn bộ tiền đơn sẽ bị gán cho từng sản phẩm trong đơn, làm doanh thu bị đếm lặp.


SELECT TOP(10)
	ProductID, Name, ProductNumber, ListPrice
FROM Production.product

-- Tiếp theo là SalesOrderHeader
SELECT TOP(10) 
	SalesOrderID, CustomerID, OrderDate, Status, SubTotal
FROM Sales.SalesOrderHeader

-- Cuối cùng là SalesOrderDetail
SELECT TOP(10) 
	SalesOrderID, SalesOrderDetailID, OrderQty, ProductID, UnitPrice, LineTotal
FROM Sales.SalesOrderDetail


-- ====================================================================================================================================== -- 
-- Bài 02 — Chọn cột và bí danh: Lấy ProductID, Name, ProductNumber, ListPrice từ Product. 
-- Đặt bí danh Name thành ProductName và ListPrice thành GiaNiemYet.
SELECT 
	ProductID, Name as ProductName, ProductNumber, ListPrice AS GiaNiemYet
FROM Production.Product


-- ====================================================================================================================================== -- 
-- Bài 03 — Kết hợp điều kiện: Lấy ProductID, Name, ProductNumber, ListPrice từ Product. 
-- Lấy sản phẩm có ListPrice từ 100 đến 1.000, gồm hai đầu mút, và Color là Black hoặc Red. Sắp xếp giá giảm dần, ProductID tăng dần khi bằng giá.
SELECT 
	ProductID, Name as ProductName, ProductNumber, ListPrice AS GiaNiemYet
FROM Production.Product
WHERE ListPrice BETWEEN 100 AND 1000 AND Color IN ('Black', 'Red') 
ORDER BY ListPrice DESC, ProductID ASC;


-- ====================================================================================================================================== -- 
-- Bài 04.1 — LIKE.Tìm sản phẩm có tên bắt đầu bằng `Mountain-`.
SELECT 
	ProductID, Name as ProductName, ProductNumber, ListPrice AS GiaNiemYet
FROM Production.Product
WHERE Name LIKE 'Mountain-%' -- % để cuối là nó sẽ bắt đầu bằng chuỗi đó

-- Bài 04.2 Viết truy vấn khác tìm sản phẩm có tên chứa `Helmet`. Trả ProductID, Name, ListPrice.
SELECT 
	ProductID, Name AS ProductName, ListPrice AS GiaNiemYet
FROM Production.Product
WHERE Name LIKE '%Helmet%' -- % để cuối là nó sẽ bắt đầu bằng chuỗi đó
	

-- ====================================================================================================================================== -- 
-- Bài 05.1 — NULL. Tìm sản phẩm chưa có Color
SELECT 
	ProductID, Name AS ProductName, ListPrice AS GiaNiemYet, Color
FROM Production.Product
WHERE Color IS NULL

-- Bài 05.2: CÁCH 1:(Sử dụng CASE WHEN)
-- Viết phiên bản hiển thị Color là `Unknown` khi NULL, không sửa dữ liệu. Giải thích vì sao `Color = NULL` không trả kết quả mong muốn.
SELECT 
	ProductID, Name AS ProductName, ListPrice AS GiaNiemYet, 
	(CASE
		WHEN Color is null THEN 'Unknown'
	END
	) AS DisplayColor
FROM Production.Product
WHERE Color IS NULL 


-- ====================================================================================================================================== -- 
-- Bài 05.2: CÁCH 1: CÁCH 2: Dùng COALESCE
SELECT 
	ProductID, Name AS ProductName, ListPrice AS GiaNiemYet, 
	COALESCE(Color, 'Unknown') as DisplayColor
FROM Production.Product
WHERE Color IS NULL 


-- ====================================================================================================================================== -- 
-- Bài 06 — Lọc ngày: Lấy đơn đã giao năm 2024: SalesOrderID, OrderDate, CustomerID, SubTotal, TotalDue trong bảng SalesOrderHeader
-- Dùng khoảng ngày có cận trên mở, không dùng YEAR trong WHERE.
SELECT 
	SalesOrderID, OrderDate, CustomerID, SubTotal, TotalDue
FROM Sales.SalesOrderHeader
WHERE Status = 5
	AND OrderDate >= '20240101'
	AND OrderDate < '20250101'
ORDER BY OrderDate, SalesOrderID -- Sắp theo ngày rồi mã đơn để phá hòa.

-- ====================================================================================================================================== -- 
-- Bài 07.1 — TOP và đồng giá. Lấy đúng 5 sản phẩm có ListPrice cao nhất, phá hòa bằng ProductID tăng dần. 
SELECT TOP(5)
	ProductID, Name as ProductName, ListPrice 
FROM Production.Product
Order By ListPrice desc, ProductID ASC

-- Bài 07.2: -- Viết truy vấn khác lấy danh sách Color không trùng và không NULL.
SELECT DISTINCT Color
FROM Production.Product
WHERE Color IS NOT NULL
Order By Color asc


-- ====================================================================================================================================== -- 
-- Bài 08 — CASE. Gắn nhãn theo thứ tự: ListPrice = 0 là `Chưa có giá bán`; 
-- trên 0 và dưới 500 là `Dưới 500`; từ 500 đến dưới 2.000 là `500 đến dưới 2000`; còn lại là `Từ 2000`. Xuất ProductID, Name, ListPrice và nhãn.
SELECT 
	ProductID, Name as ProductName, 
	(CASE
		WHEN ListPrice = 0 THEN N'Chưa có giá bán'
		WHEN ListPrice > 0 AND ListPrice < 500 THEN N'Dưới 500'
		WHEN ListPrice >= 500 and ListPrice < 2000 THEN N'500 đến dưới 2000'
	ELSE N'Từ 2000'
	END
	) AS PriceGroup
FROM Production.Product

-- ====================================================================================================================================== -- 
-- ## 4. Nhóm B — Aggregate, GROUP BY và HAVING
-- Bài 09.1 — Tổng quan giá: Trả một dòng gồm số sản phẩm, giá thấp nhất, cao nhất, giá trung bình và SUM(StandardCost).
-- CAST dùng để chuyển 1 giá trị sang 1 kiểu dữ liệu khác
SELECT Count(*) AS SoSanPham, MIN(ListPrice) AS GiaThapNhat, MAX(ListPrice) AS GiaCaoNhat, 
	Round(AVG(ListPrice),2) as GiaTrungBinh,
	CAST(SUM(StandardCost) AS Decimal(19,2)) AS ChiPhiTieuChuan
FROM PRODUCTION. PRODUCT

-- Bài 09.2 - Viết thêm phiên bản chỉ tính sản phẩm ListPrice > 0.
SELECT Count(*) AS SoSanPham, MIN(ListPrice) AS GiaThapNhat, MAX(ListPrice) AS GiaCaoNhat, 
	Round(AVG(ListPrice),2) as GiaTrungBinh,
	CAST(SUM(StandardCost) AS Decimal(19,2)) AS ChiPhiTieuChuan
FROM PRODUCTION. PRODUCT
WHERE ListPrice > 0;

-- ====================================================================================================================================== -- 
-- Bài 10 — COUNT và NULL. So sánh COUNT(*), COUNT(Color), COUNT(ProductSubcategoryID) và COUNT(DISTINCT Color) trên Product. Giải thích sự khác nhau.
SELECT 
	COUNT(*) AS SoLuongSanPham,
	COUNT(Color) AS SoLuongMauCuaSanPham,
	COUNT(ProductSubCategoryID) As SoLuongDMConCuaSanPham,
	COUNT(DISTINCT Color) AS SoLuongMauKhongTrung
FROM Production.Product


-- ====================================================================================================================================== -- 
-- Bài 11 — Trạng thái đơn - Trên toàn bộ lịch sử, 
-- đếm đơn theo Status và thêm mô tả bằng CASE: 1 In process; 2 Approved; 3 Backordered; 4 Rejected; 5 Shipped; 6 Cancelled. 
-- Giải thích vì sao kết quả hiện tại không có đủ 6 dòng.
SELECT 
	SalesOrderID,
	Status,
	(CASE
		WHEN Status = 1 THEN 'In Process'
		WHEN Status = 2 THEN 'Approved'
		WHEN Status = 3 THEN 'Backorder'
		WHEN Status = 4 THEN 'Rejected'
		WHEN Status = 5 THEN 'Shipped'
		WHEN Status = 6 THEN 'Cancelled'
	END) AS CaseStatus
FROM Sales.SalesOrderHeader

-- ====================================================================================================================================== -- 
-- Bài 12 — Báo cáo năm. Với đơn đã giao trên toàn bộ lịch sử, tính từng năm: số đơn, số khách mua khác nhau, SUM(SubTotal), SUM(TotalDue). Sắp xếp năm tăng dần.
SELECT 
	YEAR(OrderDate) AS Nam, Count(*) SoDon, 
	Count(DISTINCT CustomerID) As SoKhachMuaKhacNhau,
	CAST(SUM(SubTotal) AS decimal(20,2)) AS Revenue,
	CAST(SUM(TotalDue) AS decimal(20,2)) AS TotalDue 
FROM Sales.SalesOrderHeader
GROUP BY YEAR(OrderDate)
ORDER BY OrderDate ASC;


-- ====================================================================================================================================== -- 
-- Bài 13 — Doanh thu tháng.
-- Năm 2024, tính từng tháng: số đơn, số khách mua khác nhau và doanh thu SubTotal. Dùng ngày đầu tháng làm khóa nhóm, thay vì chỉ dùng số tháng.
-- DATEFROMPARTS: Dùng để ghép năm, tháng và ngày thành một giá trị kiểu ngày. 
-- Trong bài này: DATEFROMPARTS tạo một mốc ngày chung cho từng tháng để GROUP BY gom các đơn lại.
SELECT 
	DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate),1) AS MonthStart, -- Chuẩn hoá mỗi ngày về đầu tháng
	COUNT(*) AS SoDon,
	COUNT(DISTINCT CustomerID) AS SoKhachMuaKhacNhau,
	CAST(SUM(SubTotal) AS decimal(20,2)) AS Revenue
FROM Sales.SalesOrderHeader
WHERE OrderDate >= '20240101' -- Lấy đầu năm 2024 trở đi
  AND OrderDate < '20250101'  -- Dừng trước năm 2025
GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate),1) -- Gom các đơn cùng tháng/năm.
ORDER BY MonthStart ASC;

-- ====================================================================================================================================== -- 
-- Bài 14 — HAVING. Tìm khách có doanh thu SubTotal năm 2024 từ 100.000 trở lên. 
-- Trả CustomerID, số đơn, doanh thu; sắp xếp doanh thu giảm dần, CustomerID tăng dần. Giải thích phần nào thuộc WHERE và phần nào thuộc HAVING.
SELECT 
	CustomerID,
	Count(*) AS SoDon,
	CAST(SUM(SubTotal) AS decimal(20,2)) AS DoanhThu
FROM Sales.SalesOrderHeader
WHERE YEAR(OrderDate) = 2024
GROUP BY CustomerID
HAVING SUM(SubTotal) >= 100000
ORDER BY SUM(SubTotal) DESC, CustomerID ASC;


-- ====================================================================================================================================== -- 
 -- Bài 15 — Tổng hợp có điều kiện. Năm 2024, chia theo OnlineOrderFlag: 1 Online, 0 Offline. 
 -- Tính số đơn, doanh thu và AOV = SUM(SubTotal) / số đơn mỗi nhóm. [Viết thêm truy vấn một dòng với OnlineRevenue và OfflineRevenue bằng SUM(CASE...)]
 SELECT 
	COUNT(*) AS SoDon,
	CAST(SUM(SubTotal) AS decimal(20,2)) AS DoanhThu,
	ROUND(CAST(SUM(SubTotal) AS decimal(19,2)) / COUNT(*),2) AS AOV,
	(CASE
		WHEN OnlineOrderFlag = 1 THEN 'Online'
		WHEN OnlineOrderFlag = 0 THEN 'Offline'
	END) AS DinhDangDieuKien
 FROM Sales.SalesOrderHeader
 WHERE OrderDate >= '20240101'
	AND OrderDate < '20250101'
 GROUP BY (CASE
			WHEN OnlineOrderFlag = 1 THEN 'Online'
			WHEN OnlineOrderFlag = 0 THEN 'Offline'
		   END)

-- Bài 15.02: [Viết thêm truy vấn một dòng với OnlineRevenue và OfflineRevenue bằng SUM(CASE...)]
SELECT 
	CAST(SUM(CASE WHEN OnlineOrderFlag = 1 THEN Subtotal ELSE 0 END) AS Decimal(20,2)) AS TongDoanhThuOnline,
	CAST(SUM(CASE WHEN OnlineOrderFlag = 0 THEN Subtotal ELSE 0 END) AS Decimal(20,2)) AS TongDoanhThuOffline
FROM Sales.SalesOrderHeader
WHERE OrderDate >= '20240101'
	AND OrderDate < '20250101'


-- 5. Nhóm C — JOIN và bản ghi chưa có quan hệ
-- ====================================================================================================================================== -- 
-- Bài 16 — Đơn, khách và vùng. Lấy mọi đơn đã giao năm 2024 kèm SalesOrderID, OrderDate, CustomerID, AccountNumber của Customer, TerritoryName, SubTotal. 
--  Giữ đơn nếu thiếu vùng; kết quả vẫn một dòng mỗi đơn.
SELECT 
	SOH.SalesOrderID,
	SOH.OrderDate,
	Cus.CustomerID,
	SOH.AccountNumber,
	ST.Name AS TerritoryName,
	SOH.SubTotal AS DoanhThu
FROM Sales.SalesOrderHeader SOH
LEFT JOIN Sales.Customer Cus ON Cus.CustomerID = SOH.CustomerID
LEFT JOIN Sales.SalesTerritory ST ON ST.TerritoryID = Cus.TerritoryID
WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101';


-- ====================================================================================================================================== -- 
-- Bài 17 — Tên khách hàng: Hiển thị đủ Customer với CustomerID, AccountNumber, PersonID, StoreID, CustomerName. Nếu có StoreID thì dùng Store.Name; 
-- nếu không thì ghép FirstName, MiddleName, LastName, xử lý MiddleName NULL; nếu không có tên thì dùng `Unknown`. Dùng LEFT JOIN và kiểm tra không tăng số dòng.

SELECT
	Cus.CustomerID,
	Cus.AccountNumber,
	Cus.PersonID,
	Cus.StoreID,
	CASE	
		WHEN Cus.StoreID IS NOT NULL THEN COALESCE(s.Name, N'Unknown') -- Có StoreID thì ưu tiên tên cửa hàng
		ELSE COALESCE(NULLIF(CONCAT_WS(N' ', P.FirstName, P.MiddleName, P.LastName), N''), N'Unknow') -- Ghép tên người, xử lý thiếu tên
	END AS CustomerName,
	S.Name as StoreName
FROM Sales.Customer Cus
LEFT JOIN Person.Person P ON P.BusinessEntityID = Cus.PersonID
LEFT JOIN Sales.Store S ON S.BusinessEntityID = Cus.StoreID


-- ====================================================================================================================================== -- 
-- Bài 18 — Chi tiết bán hàng. JOIN header, detail, Product, chỉ lấy đơn đã giao năm 2024. 
-- Trả SalesOrderID, SalesOrderDetailID, OrderDate, CustomerID, ProductID, ProductName, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal. 
-- Thêm cột tự tính thành tiền để so với LineTotal.
SELECT
	SOH.SalesOrderID,
	SOD.SalesOrderDetailID,
	SOH.OrderDate,
	SOH.CustomerID,
	P.ProductID,
	P.Name AS ProductName,
	SOD.OrderQty,
	SOD.UnitPrice,
	SOD.UnitPriceDiscount,
	SOD.LineTotal,
	CAST(SOD.OrderQty * CAST(SOD.UnitPrice AS decimal(19,4)) * (1.0 - CAST(SOD.UnitPriceDiscount AS decimal(19,4))) AS decimal(28,6)) AS CalculatedLinetotal
FROM Sales.SalesOrderHeader SOH 
INNER JOIN Sales.SalesOrderDetail SOD ON SOH.SalesOrderID = SOD.SalesOrderID
INNER JOIN Production.Product P ON P.ProductID = SOD.ProductID
GROUP BY SOH.SalesOrderID,
	SOD.SalesOrderDetailID,
	SOH.OrderDate,
	SOH.CustomerID,
	P.ProductID,
	P.Name,
	SOD.OrderQty,
	SOD.UnitPrice,
	SOD.UnitPriceDiscount,
	SOD.LineTotal


-- ====================================================================================================================================== -- 
-- Bài 19 — Cây danh mục. Hiển thị đủ sản phẩm với ProductID, ProductName, SubcategoryName, CategoryName. 
-- Sản phẩm thiếu phân loại vẫn có mặt, tên phân loại hiển thị `Chưa phân loại`. Dùng alias để phân biệt ba cột Name.
SELECT 
	P.ProductID,
	P.Name AS ProductName,
	COALESCE(PS.Name, N'Chưa phân loại') AS SubCategoryName, -- Nếu Tên là NULL thì gán Chưa phân loại
	COALESCE(PC.Name, N'Chưa phân loại') AS CategoryName
FROM Production.Product P
LEFT JOIN Production.ProductSubCategory PS ON PS.ProductSubcategoryID = P.ProductSubcategoryID
LEFT JOIN Production.ProductCategory PC ON PC.ProductCategoryID = PS.ProductCategoryID


-- ====================================================================================================================================== -- 
-- Bài 20 — Khách có 0 đơn trong năm. Trả đủ 19.820 Customer, kèm số đơn đã giao năm 2024 và SUM(SubTotal). 
-- Khách không mua trong năm có cả hai chỉ tiêu bằng 0. Không JOIN detail nếu chưa cần thông tin sản phẩm.
SELECT 
	Cus.CustomerID,
	SOH.OrderDate,
	CAST(COALESCE(SUM(SOH.SubTotal),0) AS Decimal(20,2)) AS SubTotal
FROM Sales.SalesOrderHeader SOH
LEFT JOIN Sales.Customer Cus ON Cus.CustomerID = SOH.CustomerID
WHERE OrderDate >= '20240101' AND OrderDate < '20250101'
GROUP BY Cus.CustomerID, SOH.OrderDate


-- ====================================================================================================================================== -- 
-- Bài 21 — Khách chưa từng đặt đơn.
-- Dùng LEFT JOIN tìm khách không có bất kỳ đơn nào trên toàn bộ lịch sử, bất kể Status. So sánh ý nghĩa với số đơn bằng 0 ở bài 20.
SELECT
	Cus.CustomerID,
	Cus.PersonID,
	Cus.StoreID
FROM Sales.Customer Cus
LEFT JOIN Sales.SalesOrderHeader SOH ON SOH.CustomerID = Cus.CustomerID
WHERE SOH.SalesOrderID IS NULL;


-- ====================================================================================================================================== -- 
-- Bài 22 — Sản phẩm chưa bán. - Tìm sản phẩm chưa xuất hiện trong đơn đã giao nào trên toàn bộ lịch sử. 
-- Dùng LEFT JOIN với tập ProductID đã bán; giữ cả sản phẩm hoàn toàn chưa có detail.

-- CTE: Tập sản phẩm TỪNG BÁN qua đơn đã giao
WITH SoldProduct AS( 
	SELECT DISTINCT SOD.ProductID -- Mỗi sản phẩm đã bán chỉ giữ 1 mã
	FROM Sales.SalesOrderDetail SOD 
	INNER JOIN Sales.SalesOrderHeader SOH ON SOH.SalesOrderID = SOD.SalesOrderID
	WHERE SOH.Status = 5 -- Xét toàn bộ lịch sử đơn đã giao 
) 

SELECT
	P.ProductID, P.Name AS ProductName -- Lấy thông tin sản phẩm chưa từng bán
FROM Production.Product P -- Giữ tất cả sản phẩm ban đầu
LEFT JOIN SoldProduct SP ON SP.ProductID = P.ProductID 
WHERE SP.ProductID IS NULL -- Sản phẩm này chưa được bán qua đơn đã giao


-- ====================================================================================================================================== -- 
-- Bài 23 — Doanh thu danh mục. Năm 2024, tính ProductCategoryID, CategoryName, số lượng bán và SUM(LineTotal). 
-- Giữ mọi danh mục, không phát sinh là 0. Kiểm tra riêng có dòng bán nào thiếu danh mục không để tránh bỏ sót khi đối soát tổng.
	SELECT 
		PC.ProductCategoryID, 
		PC.Name AS CategoryName,
		COALESCE(SUM(CAST(SOD.OrderQty AS bigint)),0) AS UnitSold,
		CAST(COALESCE(SUM(SOD.LineTotal),0) AS Decimal(20,2)) AS Revenue
	FROM Production.Product P
	LEFT JOIN Production.ProductSubcategory PS ON PS.ProductSubcategoryID = P.ProductSubcategoryID
	LEFT JOIN Production.ProductCategory PC ON PC.ProductCategoryID = PS.ProductCategoryID
	INNER JOIN Sales.SalesOrderDetail SOD ON SOD.ProductID = P.ProductID
	INNER JOIN Sales.SalesOrderHeader SOH ON SOH.SalesOrderID = SOD.SalesOrderID
	WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101' and SOH.Status = 5
	GROUP BY PC.ProductCategoryID, 
			PC.Name;

-- =============================================================================================================================================== -- 
-- CÁCH 2: 
WITH CategorySales AS ( -- Tạo tập bán hàng tổng hợp theo danh mục.
    SELECT ps.ProductCategoryID, -- Khóa danh mục lấy qua danh mục con.
        SUM(CAST(d.OrderQty AS bigint)) AS UnitsSold, -- Cộng số lượng bằng kiểu bigint để tránh giới hạn nhỏ.
        SUM(d.LineTotal) AS Revenue -- Cộng tiền hàng, chưa làm tròn.
    FROM Sales.SalesOrderHeader AS h -- Nguồn để lọc ngày và trạng thái.
    INNER JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID -- Lấy các dòng bán của đơn.
    INNER JOIN Production.Product AS p ON p.ProductID = d.ProductID -- Tra phân loại sản phẩm.
    LEFT JOIN Production.ProductSubcategory AS ps ON ps.ProductSubcategoryID = p.ProductSubcategoryID -- Giữ cả nhóm chưa phân loại.
    WHERE h.Status = 5 -- Chỉ xét đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn năm 2024.
    GROUP BY ps.ProductCategoryID -- Tổng hợp từng danh mục, có thể có nhóm NULL.
) -- Kết thúc tập tổng hợp.
SELECT pc.ProductCategoryID, pc.Name AS CategoryName, -- Giữ thông tin mọi danh mục chính.
    COALESCE(cs.UnitsSold, 0) AS UnitsSold, -- Không bán thì hiển thị số lượng 0.
    CAST(COALESCE(cs.Revenue, 0) AS decimal(20,2)) AS Revenue -- Không bán thì hiển thị tiền 0.
FROM Production.ProductCategory AS pc -- Bảng danh mục là phía được giữ đủ.
LEFT JOIN CategorySales AS cs ON cs.ProductCategoryID = pc.ProductCategoryID -- Ghép số liệu đã tổng hợp.
ORDER BY pc.ProductCategoryID; -- Sắp theo mã danh mục.


-- =============================================================================================================================================== -- 
-- Bài 24 — Doanh thu vùng. Năm 2024, trả đủ SalesTerritory với TerritoryID, Name, CountryRegionCode, [Group], số đơn đã giao và SUM(SubTotal). 
-- Vùng không có đơn hiển thị 0. Tính từ header để tránh nhân lặp tiền đơn.
SELECT 
	ST.TerritoryID, ST.Name AS TerritoryName, ST.CountryRegionCode, ST.[Group], -- Chọn thuộc tính vùng(để ngoặc vì GROUP Là keyword của SQL trong Group by)
	COUNT(SOH.SalesOrderID) AS OrderCount, -- Đếm đơn thật sự ghép được trong danh mục vùng
	CAST(COALESCE(SUM(SOH.Subtotal),0) AS Decimal(20,2)) AS Revenue -- Cộng tiền header đúng lần mỗi đơn
FROM Sales.SalesTerritory ST 
LEFT JOIN Sales.SalesOrderHeader SOH ON SOH.TerritoryID = ST.TerritoryID
							AND SOH.Status = 5
							AND SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101'
GROUP BY ST.TerritoryID, ST.Name, ST.CountryRegionCode,  ST.[Group]

-->: Giải thích: [Group] là nhóm khu vực lớn như North America, Europe hoặc Pacific
--> Nếu đưa h.Status = 5 và khoảng ngày vào WHERE, những vùng không có đơn phù hợp sẽ có các cột h là NULL; WHERE sẽ loại các dòng đó. 
-- Khi ấy vùng không có đơn sẽ biến mất khỏi kết quả, dù câu truy vấn dùng LEFT JOIN.(Dễ hiểu là dữ lại các vùng không có đơn phù hợp


-- =============================================================================================================================================== -- 
-- ## 6. Nhóm D — Subquery, EXISTS và tập hợp
-- Bài 25 — Giá trên trung bình. Tìm sản phẩm có ListPrice cao hơn trung bình ListPrice của các sản phẩm có ListPrice > 0. 
-- Ghi rõ tập tính trung bình, không để giá 0 làm đổi ý nghĩa so sánh.

SELECT 
	P.ProductID, P.Name AS ProductName,
	P.ListPrice 
FROM Production.Product P
WHERE P.ListPrice > ( SELECT AVG(CAST(P1.ListPrice AS Decimal(19,4)))
					  FROM Production.Product P1
					  WHERE P1.ListPrice > 0)

-- =============================================================================================================================================== -- 
-- Bài 26 — So với danh mục con: Dùng correlated subquery tìm sản phẩm có giá cao hơn trung bình của chính ProductSubcategoryID đó. 
-- Cả sản phẩm đầu ra và tập tính trung bình phải có ListPrice > 0; loại sản phẩm chưa có ProductSubcategoryID.
SELECT
	P.ProductID,
	P.Name AS ProductName,
	P.ProductSubcategoryID,
	P.ListPrice
FROM Production.Product P
WHERE P.ListPrice > (SELECT AVG(CAST(P1.ListPrice AS Decimal(19,4)))
					 FROM Production.Product P1
					 WHERE P1.ProductSubcategoryID = P.ProductSubcategoryID -- Liên hệ với danh mục con của dòng người
							AND P1.ListPrice > 0
					 )
	AND P.ListPrice > 0
	AND P.ProductSubcategoryID IS NOT NULL; -- Loại sản phẩm chưa có ProductSubCategoryID



-- =============================================================================================================================================== -- 
-- Bài 27 — EXISTS. Tìm khách đã mua ít nhất một sản phẩm thuộc danh mục `Bikes` năm 2024 qua đơn đã giao. 
-- Mỗi CustomerID xuất hiện một lần dù mua nhiều xe hoặc nhiều đơn.
SELECT
	Cus.CustomerID
FROM Sales.Customer Cus
WHERE EXISTS (SELECT 1 -- Xác nhận tồn tại.
			  FROM Sales.SalesOrderHeader SOH -- Bắt đầu từ các đơn.
			  INNER JOIN Sales.SalesOrderDetail SOD ON SOD.SalesOrderID = SOH.SalesOrderID -- Đi tới sản phẩm trong đơn.
			  INNER JOIN Production.Product P ON P.ProductID = SOD.ProductID -- Tìm phân loại sản phẩm.
			  INNER JOIN Production.ProductSubcategory PS ON PS.ProductSubcategoryID = P.ProductSubcategoryID -- Đi lên danh mục con.
			  INNER JOIN Production.ProductCategory PC ON PC.ProductCategoryID = PS.ProductCategoryID -- Đi lên danh mục chính.
			  WHERE PC.Name = 'Bikes' AND SOH.Status = 5
				AND SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101'
				AND SOH.CustomerID = Cus.CustomerID -- Chỉ kiểm tra đơn của khách đang xét bên ngoài.
			 )


-- =============================================================================================================================================== -- 
-- Bài 28 — NOT EXISTS. Tìm khách không có đơn đã giao năm 2024 bằng NOT EXISTS. 
-- Đối chiếu với các dòng số đơn 0 ở bài 20; giải thích vì sao khác khách chưa từng đặt đơn ở bài 21.
SELECT
	Cus.CustomerID
FROM Sales.Customer Cus
WHERE NOT EXISTS (SELECT 1 -- Xác nhận tồn tại.
			  FROM Sales.SalesOrderHeader SOH -- Bắt đầu từ các đơn.
			  WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101'
					AND SOH.CustomerID = Cus.CustomerID AND SOH.Status = 5
				 )


-- =============================================================================================================================================== -- 
-- Bài 29 — Đơn lớn hơn trung bình. Trong các đơn đã giao năm 2024, tìm đơn có SubTotal lớn hơn SubTotal trung bình của chính tập đó. 
-- Trả SalesOrderID, OrderDate, CustomerID, SubTotal.
SELECT 
	SOH.SalesOrderID,
	SOH.OrderDate,
	SOH.CustomerID,
	SOH.SubTotal
FROM Sales.SalesOrderHeader SOH
WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101' AND SOH.Status = 5
	AND SOH.SubTotal > (SELECT AVG(Cast(SOH.Subtotal AS Decimal(19,4)))
						FROM Sales.SalesOrderHeader SOH1
						WHERE SOH1.OrderDate >= '20240101' AND SOH1.OrderDate < '20250101' AND SOH1.Status = 5
						);


-- =============================================================================================================================================== -- 
-- Bài 30 — Top khách. Dùng CTE hoặc derived table tổng hợp SubTotal theo CustomerID năm 2024, lấy đúng 10 khách doanh thu cao nhất. 
-- Phá hòa bằng CustomerID nhỏ hơn. Ghép tên theo quy tắc bài 17 sau khi tổng hợp.
WITH TOPDoanhThuKhachHang AS(
	SELECT TOP(10)
		SOH.CustomerID,
		SUM(SOH.Subtotal) AS TongDoanhThu
	FROM Sales.SalesOrderHeader SOH
	WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101' AND SOH.Status = 5
	GROUP BY SOH.CustomerID
	ORDER BY SUM(SOH.Subtotal) DESC, SOH.CustomerID ASC -- Phá hoà bằng CustomerID nhỏ hơn
)

SELECT 
	T.CustomerID,
	CASE WHEN Cus.StoreID IS NOT NULL THEN COALESCE(S.Name, N'Unknown')
	ELSE COALESCE(NULLIF(CONCAT_WS(N' ', P.FirstName, P.MiddleName, P.LastName), N''), N'Unknown') END AS CustomerName,
	CAST(T.TongDoanhThu AS Decimal(20,2)) AS TongDoanhThu
FROM TOPDoanhThuKhachHang T
LEFT JOIN Sales.Customer Cus ON Cus.CustomerID = T.CustomerID
LEFT JOIN Person.Person P ON Cus.PersonID = P.BusinessEntityID
LEFT JOIN Sales.Store S ON S.BusinessEntityID = Cus.StoreID
ORDER BY T.TongDoanhThu DESC, Cus.CustomerID ASC;

-- =============================================================================================================================================== -- 
-- Bài 31 — UNION và UNION ALL. Tập A là CustomerID mua qua đơn đã giao năm 2023; tập B tương tự cho năm 2024.
-- Mỗi tập không trùng nội bộ. Ghép bằng UNION rồi UNION ALL; giải thích chênh lệch số dòng theo khách mua cả hai năm.
/*

- DISTINCT trong A/B loại nhiều đơn của một khách trong cùng năm; như vậy một người xuất hiện tối đa một lần mỗi tập.
- UNION loại phần khách chung giữa hai tập; UNION ALL giữ cả hai lần xuất hiện của người mua cả hai năm.
- CTE chỉ có hiệu lực với một câu lệnh ngay sau định nghĩa. Phải khai báo lại A/B cho truy vấn thứ hai; chúng không tồn tại như bảng lâu dài.
*/
SELECT
	DISTINCT SOH.CustomerID
FROM Sales.SalesOrderHeader SOH
WHERE SOH.OrderDate >= '20230101' AND SOH.OrderDate < '20240101' AND SOH.Status = 5

UNION

SELECT 
	DISTINCT SOH.CustomerID
FROM Sales.SalesOrderHeader SOH
WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101' AND SOH.Status = 5

--======--
SELECT
	DISTINCT SOH.CustomerID
FROM Sales.SalesOrderHeader SOH
WHERE SOH.OrderDate >= '20230101' AND SOH.OrderDate < '20240101' AND SOH.Status = 5

UNION ALL

SELECT 
	DISTINCT SOH.CustomerID
FROM Sales.SalesOrderHeader SOH
WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101' AND SOH.Status = 5


-- =============================================================================================================================================== -- 
-- ## 7. Nhóm E — Hàm ngày, CTE và window function
-- Bài 32 — Thời gian giao. Trên toàn bộ lịch sử đơn đã giao có ShipDate, tính DATEDIFF theo ngày từ OrderDate đến ShipDate. 
-- Tìm mọi đơn có số ngày lớn nhất. 
-- Giải thích vì sao không dùng ModifiedDate thay OrderDate.

-- CTE ShippingDays: Tạo DaysToShip cho mỗi đơn có ngày giao. MAX tìm số ngày lớn nhất của tập đã tính
-- WHERE DaysToShip = MAX(...) giữ mọi đơn đồng hạng. TOP (1) sẽ bỏ các trường hợp còn lại nếu có nhiều đơn cùng lớn nhất.
-- DATEDIFF(day) đếm số lần đi qua ranh giới ngày; nó không đo chính xác số khoảng 24 giờ khi ngày có phần giờ.

WITH ShippingDays AS(
SELECT 
	SOH.SalesOrderID,
	SOH.OrderDate,
	SOH.ShipDate,
	DATEDIFF(day, SOH.OrderDate, SOH.ShipDate) AS DaysToShip -- Đếm khoảng cách theo ranh giới ngày
FROM Sales.SalesOrderHeader SOH
WHERE SOH.Status = 5 AND SOH.ShipDate IS NOT NULL
)

SELECT
	SalesOrderID,
	OrderDate,
	ShipDate,
	DaysToShip
FROM ShippingDays sd
WHERE DaysToShip = (SELECT MAX(Sd1.DaysToShip)
					FROM ShippingDays sd1
					);


-- =============================================================================================================================================== -- 
-- Bài 33 — Đơn mới nhất mỗi khách. Dùng ROW_NUMBER lấy đúng một đơn đã giao mới nhất (mỗi khách - Sử dụng partition by) trên toàn bộ lịch sử. 
-- Nếu cùng OrderDate, chọn SalesOrderID lớn hơn. 
-- Trả CustomerID, SalesOrderID, OrderDate, SubTotal; không cần bổ sung khách chưa có đơn.

WITH RankedOrrder AS(
SELECT
	SOH.CustomerID,
	SOH.SalesOrderID,
	SOH.OrderDate,
	SOH.SubTotal,
	ROW_NUMBER () OVER (PARTITION BY SOH.CustomerID ORDER BY OrderDate DESC, SalesOrderID DESC) AS rn
FROM Sales.SalesOrderHeader SOH
WHERE SOH.Status = 5
)

SELECT
	 CustomerID,
	 SalesOrderID,
	 OrderDate,
	 SubTotal,
	 rn
FROM RankedOrrder
WHERE rn = 1; -- Chỉ giữ những đơn đứng đầu của mỗi khách & Vì sắp theo ngày giảm dần nên đơn mới nhất được đánh số 1


-- =============================================================================================================================================== -- 
-- Bài 34 — Xếp hạng sản phẩm. Tổng hợp LineTotal năm 2024 cho từng sản phẩm có danh mục chính; sản phẩm chưa bán có doanh thu 0. 
-- DENSE_RANK theo doanh thu giảm dần trong mỗi ProductCategoryID, lấy hạng <= 3. 
-- Giữ đồng hạng, không thêm ProductID vào biểu thức xếp hạng. Loại sản phẩm chưa phân loại khỏi bài này.

WITH ProductSales AS(
	SELECT
		SOD.ProductID,
		SUM(SOD.LineTotal) AS Revenue
	FROM Sales.SalesOrderHeader SOH
	INNER JOIN Sales.SalesOrderDetail SOD ON SOD.SalesOrderID = SOH.SalesOrderID
	WHERE SOH.OrderDate >= '20240101' AND SOH.OrderDate < '20250101' AND SOH.Status = 5
	GROUP BY SOD.ProductID
), ClassifiedProducts AS(
	SELECT P.ProductID, P.Name AS ProductName, pc.ProductCategoryID, pc.Name AS CategoryName,
		  COALESCE(ProS.Revenue, 0) AS Revenue -- Sản phẩm chưa bán được tính doanh thu 0.
	FROM Production.Product P
	INNER JOIN Production.ProductSubcategory PS ON PS.ProductSubcategoryID = P.ProductSubcategoryID
	INNER JOIN Production.ProductCategory PC ON PC.ProductCategoryID = PS.ProductCategoryID
	LEFT JOIN ProductSales ProS ON ProS.ProductID = P.ProductID
), RankedProducts AS(
	SELECT cp.*,
		DENSE_RANK () OVER(PARTITION BY CP.ProductCategoryID Order By CP.Revenue DESC) AS RevenueRank
	FROM ClassifiedProducts cp
)
SELECT
    ProductCategoryID,
    CategoryName,
    ProductID,
    ProductName,
    Revenue,
    RevenueRank
FROM RankedProducts
WHERE RevenueRank <= 3
ORDER BY ProductCategoryID, RevenueRank, ProductID;

		

