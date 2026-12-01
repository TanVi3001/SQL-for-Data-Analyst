-- Đáp án đầy đủ theo BAI_TAP_THUC_HANH_SQL.md; giải thích từng bài nằm trong file Markdown cùng tên.
USE AdventureWorks2025; -- Chọn database chứa dữ liệu thực hành.
GO -- Tách batch sau khi chọn database.
SET NOCOUNT ON; -- Tắt thông báo số dòng tác động để dễ xem bảng kết quả.
GO -- Kết thúc phần thiết lập dùng chung.

-- ===== BAI 01 =====
-- Bài 01 — Khám phá dữ liệu
-- ĐỀ BÀI:
-- Xem 10 dòng đầu của Product, SalesOrderHeader và SalesOrderDetail. Chọn cột nghiệp vụ, sắp xếp theo khóa chính; không lấy XML hoặc rowguid. Xác định bảng nào có một dòng mỗi đơn và bảng nào có nhiều dòng mỗi đơn.
SELECT TOP (10) -- Chỉ lấy 10 sản phẩm sau khi sắp xếp.
    p.ProductID, p.Name, p.ProductNumber, p.ListPrice -- Chọn cột nghiệp vụ của sản phẩm.
FROM Production.Product AS p -- Đọc bảng sản phẩm, đặt tên ngắn là p.
ORDER BY p.ProductID; -- Lấy theo mã sản phẩm tăng dần.

SELECT TOP (10) -- Chỉ lấy 10 đơn đầu tiên theo mã.
    h.SalesOrderID, h.CustomerID, h.OrderDate, h.Status, h.SubTotal -- Chọn thông tin cấp đơn.
FROM Sales.SalesOrderHeader AS h -- Mỗi dòng nguồn là một đơn hàng.
ORDER BY h.SalesOrderID; -- Xác định rõ 10 đơn nào được lấy.

SELECT TOP (10) -- Chỉ lấy 10 dòng chi tiết đầu tiên.
    d.SalesOrderID, d.SalesOrderDetailID, d.ProductID, d.OrderQty, d.LineTotal -- Chọn dữ liệu cấp dòng hàng.
FROM Sales.SalesOrderDetail AS d -- Đọc chi tiết đơn hàng.
ORDER BY d.SalesOrderID, d.SalesOrderDetailID; -- Sắp xếp bằng đầy đủ khóa chính.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 02 =====
-- Bài 02 — Chọn cột và bí danh
-- ĐỀ BÀI:
-- Lấy ProductID, Name, ProductNumber, ListPrice từ Product. Đặt bí danh Name thành ProductName và ListPrice thành GiaNiemYet.
SELECT -- Bắt đầu danh sách cột cần xem.
    p.ProductID, -- Lấy mã sản phẩm.
    p.Name AS ProductName, -- Hiển thị cột Name dưới tên ProductName.
    p.ProductNumber, -- Lấy mã hàng dùng trong nghiệp vụ.
    p.ListPrice AS GiaNiemYet -- Đặt tên dễ đọc cho giá niêm yết.
FROM Production.Product AS p -- Nguồn là bảng sản phẩm.
ORDER BY p.ProductID; -- Sắp xếp mã tăng dần để dễ đối chiếu.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 03 =====
-- Bài 03 — Kết hợp điều kiện
-- ĐỀ BÀI:
-- Lấy sản phẩm có ListPrice từ 100 đến 1.000, gồm hai đầu mút, và Color là Black hoặc Red. Sắp xếp giá giảm dần, ProductID tăng dần khi bằng giá.
SELECT p.ProductID, p.Name, p.ListPrice, p.Color -- Hiển thị thông tin để kiểm tra điều kiện.
FROM Production.Product AS p -- Đọc sản phẩm.
WHERE p.ListPrice BETWEEN 100 AND 1000 -- Giữ giá từ 100 đến 1000, gồm hai đầu mút.
  AND p.Color IN (N'Black', N'Red') -- Chỉ giữ một trong hai màu này.
ORDER BY p.ListPrice DESC, p.ProductID ASC; -- Giá cao trước; bằng giá thì mã nhỏ trước.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 04 =====
-- Bài 04 — LIKE
-- ĐỀ BÀI:
-- Tìm sản phẩm có tên bắt đầu bằng `Mountain-`. Viết truy vấn khác tìm sản phẩm có tên chứa `Helmet`. Trả ProductID, Name, ListPrice.
SELECT p.ProductID, p.Name, p.ListPrice -- Chọn thông tin sản phẩm.
FROM Production.Product AS p -- Đọc danh sách sản phẩm.
WHERE p.Name LIKE N'Mountain-%' -- Tên bắt đầu chính xác bằng Mountain-.
ORDER BY p.ProductID; -- Sắp xếp để kết quả dễ xem.

SELECT p.ProductID, p.Name, p.ListPrice -- Chọn cùng cấu trúc cột cho truy vấn thứ hai.
FROM Production.Product AS p -- Đọc lại bảng sản phẩm.
WHERE p.Name LIKE N'%Helmet%' -- Tên chứa Helmet ở bất kỳ vị trí nào.
ORDER BY p.ProductID; -- Sắp xếp theo mã.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 05 =====
-- Bài 05 — NULL
-- ĐỀ BÀI:
-- Tìm sản phẩm chưa có Color. Viết phiên bản hiển thị Color là `Unknown` khi NULL, không sửa dữ liệu. Giải thích vì sao `Color = NULL` không trả kết quả mong muốn.
SELECT p.ProductID, p.Name, p.Color -- Hiển thị màu gốc, có thể là NULL.
FROM Production.Product AS p -- Đọc bảng sản phẩm.
WHERE p.Color IS NULL -- Kiểm tra thiếu màu bằng IS NULL.
ORDER BY p.ProductID; -- Sắp xếp mã tăng dần.

SELECT p.ProductID, p.Name, COALESCE(p.Color, N'Unknown') AS DisplayColor -- Thay NULL bằng Unknown trong kết quả.
FROM Production.Product AS p -- Nguồn dữ liệu vẫn không thay đổi.
WHERE p.Color IS NULL -- Vẫn chỉ lấy sản phẩm thiếu màu.
ORDER BY p.ProductID; -- Giữ thứ tự giống truy vấn đầu.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 06 =====
-- Bài 06 — Lọc ngày
-- ĐỀ BÀI:
-- Lấy đơn đã giao năm 2024: SalesOrderID, OrderDate, CustomerID, SubTotal, TotalDue. Dùng khoảng ngày có cận trên mở, không dùng YEAR trong WHERE.
SELECT h.SalesOrderID, h.OrderDate, h.CustomerID, h.SubTotal, h.TotalDue -- Chọn cột đề yêu cầu.
FROM Sales.SalesOrderHeader AS h -- Mỗi dòng là một đơn.
WHERE h.Status = 5 -- Chỉ lấy đơn đã giao.
  AND h.OrderDate >= '20240101' -- Bao gồm đầu năm 2024.
  AND h.OrderDate < '20250101' -- Loại đầu năm 2025 trở đi.
ORDER BY h.OrderDate, h.SalesOrderID; -- Sắp theo ngày rồi mã đơn để phá hòa.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 07 =====
-- Bài 07 — TOP và đồng giá
-- ĐỀ BÀI:
-- Lấy đúng 5 sản phẩm có ListPrice cao nhất, phá hòa bằng ProductID tăng dần. Viết truy vấn khác lấy danh sách Color không trùng và không NULL.
SELECT TOP (5) p.ProductID, p.Name, p.ListPrice -- Chọn đúng 5 sản phẩm.
FROM Production.Product AS p -- Đọc bảng sản phẩm.
ORDER BY p.ListPrice DESC, p.ProductID ASC; -- Giá cao trước, bằng giá chọn mã nhỏ trước.

SELECT DISTINCT p.Color -- Mỗi màu chỉ xuất hiện một lần.
FROM Production.Product AS p -- Đọc màu từ sản phẩm.
WHERE p.Color IS NOT NULL -- Loại giá trị màu chưa biết.
ORDER BY p.Color; -- Sắp danh sách màu theo collation.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 08 =====
-- Bài 08 — CASE
-- ĐỀ BÀI:
-- Gắn nhãn theo thứ tự: ListPrice = 0 là `Chưa có giá bán`; trên 0 và dưới 500 là `Dưới 500`; từ 500 đến dưới 2.000 là `500 đến dưới 2000`; còn lại là `Từ 2000`. Xuất ProductID, Name, ListPrice và nhãn.
SELECT p.ProductID, p.Name, p.ListPrice, -- Hiển thị sản phẩm và giá gốc.
    CASE -- Bắt đầu phân loại theo thứ tự các điều kiện.
        WHEN p.ListPrice = 0 THEN N'Chưa có giá bán' -- Tách giá 0 trước.
        WHEN p.ListPrice > 0 AND p.ListPrice < 500 THEN N'Dưới 500' -- Nhóm giá dương dưới 500.
        WHEN p.ListPrice >= 500 AND p.ListPrice < 2000 THEN N'500 đến dưới 2000' -- Bao gồm 500, loại 2000.
        ELSE N'Từ 2000' -- Các giá còn lại của dữ liệu này thuộc nhóm cao nhất.
    END AS PriceGroup -- Kết thúc CASE và đặt tên cột mới.
FROM Production.Product AS p -- Đọc bảng sản phẩm.
ORDER BY p.ProductID; -- Giữ thứ tự mã dễ tra cứu.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 09 =====
-- Bài 09 — Tổng quan giá
-- ĐỀ BÀI:
-- Trả một dòng gồm số sản phẩm, giá thấp nhất, cao nhất, giá trung bình và SUM(StandardCost). Viết thêm phiên bản chỉ tính sản phẩm ListPrice > 0. Giải thích vì sao SUM(StandardCost) này không phải tổng giá trị tồn kho.
SELECT COUNT(*) AS ProductCount, -- Đếm tất cả sản phẩm.
    MIN(p.ListPrice) AS MinPrice, MAX(p.ListPrice) AS MaxPrice, -- Tìm giá thấp nhất và cao nhất.
    CAST(AVG(CAST(p.ListPrice AS decimal(19,4))) AS decimal(20,2)) AS AvgPrice, -- Tính trung bình rồi làm tròn đầu ra.
    CAST(SUM(p.StandardCost) AS decimal(20,2)) AS SumStandardCost -- Cộng giá vốn đơn vị của các dòng sản phẩm.
FROM Production.Product AS p; -- Truy vấn đầu không lọc giá 0.

SELECT COUNT(*) AS ProductCount, -- Đếm số sản phẩm còn lại sau lọc.
    MIN(p.ListPrice) AS MinPrice, MAX(p.ListPrice) AS MaxPrice, -- Tìm min/max trong nhóm có giá dương.
    CAST(AVG(CAST(p.ListPrice AS decimal(19,4))) AS decimal(20,2)) AS AvgPrice, -- Trung bình chỉ trên sản phẩm giá dương.
    CAST(SUM(p.StandardCost) AS decimal(20,2)) AS SumStandardCost -- Tổng StandardCost của chính tập đã lọc.
FROM Production.Product AS p -- Đọc sản phẩm.
WHERE p.ListPrice > 0; -- Loại giá 0 trước khi tổng hợp.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 10 =====
-- Bài 10 — COUNT và NULL
-- ĐỀ BÀI:
-- So sánh COUNT(*), COUNT(Color), COUNT(ProductSubcategoryID) và COUNT(DISTINCT Color) trên Product. Giải thích sự khác nhau.
SELECT COUNT(*) AS AllProducts, -- Đếm mọi dòng sản phẩm.
    COUNT(p.Color) AS ProductsWithColor, -- Chỉ đếm sản phẩm có màu.
    COUNT(p.ProductSubcategoryID) AS ProductsWithSubcategory, -- Chỉ đếm sản phẩm được gán danh mục con.
    COUNT(DISTINCT p.Color) AS DistinctColors -- Đếm số màu khác nhau, bỏ NULL.
FROM Production.Product AS p; -- Tổng hợp toàn bộ bảng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 11 =====
-- Bài 11 — Trạng thái đơn
-- ĐỀ BÀI:
-- Trên toàn bộ lịch sử, đếm đơn theo Status và thêm mô tả bằng CASE: 1 In process; 2 Approved; 3 Backordered; 4 Rejected; 5 Shipped; 6 Cancelled. Giải thích vì sao kết quả hiện tại không có đủ 6 dòng.
SELECT h.Status, -- Hiển thị mã trạng thái dùng để nhóm.
    CASE h.Status -- Ánh xạ từng mã sang nhãn dễ đọc.
        WHEN 1 THEN N'In process' -- Đang xử lý.
        WHEN 2 THEN N'Approved' -- Đã duyệt.
        WHEN 3 THEN N'Backordered' -- Chờ bổ sung hàng.
        WHEN 4 THEN N'Rejected' -- Bị từ chối.
        WHEN 5 THEN N'Shipped' -- Đã giao/xuất hàng theo quy ước đề.
        WHEN 6 THEN N'Cancelled' -- Đã hủy.
        ELSE N'Unknown' -- Nhánh dự phòng nếu xuất hiện mã khác.
    END AS StatusName, -- Đặt tên cột mô tả.
    COUNT(*) AS OrderCount -- Đếm đơn trong từng mã trạng thái.
FROM Sales.SalesOrderHeader AS h -- Xét toàn bộ lịch sử, không lọc năm hoặc Status.
GROUP BY h.Status -- Mỗi Status xuất hiện tạo một nhóm.
ORDER BY h.Status; -- Sắp tăng theo mã.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 12 =====
-- Bài 12 — Báo cáo năm
-- ĐỀ BÀI:
-- Với đơn đã giao trên toàn bộ lịch sử, tính từng năm: số đơn, số khách mua khác nhau, SUM(SubTotal), SUM(TotalDue). Sắp xếp năm tăng dần.
SELECT YEAR(h.OrderDate) AS OrderYear, -- Chuyển ngày đặt thành khóa nhóm năm.
    COUNT(*) AS OrderCount, -- Đếm đơn của năm.
    COUNT(DISTINCT h.CustomerID) AS PurchasingCustomers, -- Đếm khách khác nhau trong năm.
    CAST(SUM(h.SubTotal) AS decimal(20,2)) AS Revenue, -- Tổng tiền hàng, làm tròn đầu ra.
    CAST(SUM(h.TotalDue) AS decimal(20,2)) AS TotalDue -- Tổng tiền phải trả gồm thuế/phí.
FROM Sales.SalesOrderHeader AS h -- Đọc nguồn cấp đơn để không nhân tiền.
WHERE h.Status = 5 -- Chỉ tính đơn đã giao, xét toàn bộ lịch sử.
GROUP BY YEAR(h.OrderDate) -- Gom theo năm.
ORDER BY OrderYear; -- Hiển thị đúng trình tự thời gian.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 13 =====
-- Bài 13 — Doanh thu tháng
-- ĐỀ BÀI:
-- Năm 2024, tính từng tháng: số đơn, số khách mua khác nhau và doanh thu SubTotal. Dùng ngày đầu tháng làm khóa nhóm, thay vì chỉ dùng số tháng.
SELECT DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) AS MonthStart, -- Chuẩn hóa mỗi ngày về đầu tháng.
    COUNT(*) AS OrderCount, -- Đếm đơn đã lọc trong tháng.
    COUNT(DISTINCT h.CustomerID) AS PurchasingCustomers, -- Đếm khách mua khác nhau trong tháng.
    CAST(SUM(h.SubTotal) AS decimal(20,2)) AS Revenue -- Tính doanh thu rồi làm tròn khi xuất.
FROM Sales.SalesOrderHeader AS h -- Nguồn có một dòng mỗi đơn.
WHERE h.Status = 5 -- Chỉ tính đơn đã giao.
  AND h.OrderDate >= '20240101' -- Lấy đầu năm 2024 trở đi.
  AND h.OrderDate < '20250101' -- Dừng trước năm 2025.
GROUP BY DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) -- Gom các đơn cùng tháng/năm.
ORDER BY MonthStart; -- Sắp tháng tăng dần.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 14 =====
-- Bài 14 — HAVING
-- ĐỀ BÀI:
-- Tìm khách có doanh thu SubTotal năm 2024 từ 100.000 trở lên. Trả CustomerID, số đơn, doanh thu; sắp xếp doanh thu giảm dần, CustomerID tăng dần. Giải thích phần nào thuộc WHERE và phần nào thuộc HAVING.
SELECT h.CustomerID, -- Hiển thị khóa khách hàng.
    COUNT(*) AS OrderCount, -- Đếm số đơn đủ điều kiện của khách.
    CAST(SUM(h.SubTotal) AS decimal(20,2)) AS Revenue -- Cộng doanh thu khách rồi định dạng tiền.
FROM Sales.SalesOrderHeader AS h -- Đọc các đơn hàng.
WHERE h.Status = 5 -- Lọc trạng thái trước tổng hợp.
  AND h.OrderDate >= '20240101' -- Lọc cận đầu năm.
  AND h.OrderDate < '20250101' -- Lọc cận cuối năm dạng mở.
GROUP BY h.CustomerID -- Tạo một nhóm cho mỗi khách.
HAVING SUM(h.SubTotal) >= 100000 -- Giữ cả khách đạt đúng 100000.
ORDER BY SUM(h.SubTotal) DESC, h.CustomerID; -- Xếp theo tiền chưa làm tròn rồi mã khách.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 15 =====
-- Bài 15 — Tổng hợp có điều kiện
-- ĐỀ BÀI:
-- Năm 2024, chia theo OnlineOrderFlag: 1 Online, 0 Offline. Tính số đơn, doanh thu và AOV = SUM(SubTotal) / số đơn mỗi nhóm. Viết thêm truy vấn một dòng với OnlineRevenue và OfflineRevenue bằng SUM(CASE...).
SELECT CASE WHEN h.OnlineOrderFlag = 1 THEN N'Online' ELSE N'Offline' END AS SalesChannel, -- Đặt nhãn kênh.
    COUNT(*) AS OrderCount, -- Đếm đơn của từng kênh.
    CAST(SUM(h.SubTotal) AS decimal(20,2)) AS Revenue, -- Tính tổng tiền hàng của kênh.
    CAST(AVG(CAST(h.SubTotal AS decimal(19,4))) AS decimal(20,2)) AS AOV -- Trung bình SubTotal tương đương tổng/số đơn.
FROM Sales.SalesOrderHeader AS h -- Mỗi dòng nguồn là một đơn.
WHERE h.Status = 5 -- Chỉ tính đơn đã giao.
  AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn năm 2024.
GROUP BY h.OnlineOrderFlag -- Tách hai nhóm 0 và 1.
ORDER BY h.OnlineOrderFlag DESC; -- Hiển thị Online trước.

SELECT -- Truy vấn thứ hai trả một dòng tổng hợp.
    CAST(SUM(CASE WHEN h.OnlineOrderFlag = 1 THEN h.SubTotal ELSE 0 END) AS decimal(20,2)) AS OnlineRevenue, -- Chỉ cộng tiền online.
    CAST(SUM(CASE WHEN h.OnlineOrderFlag = 0 THEN h.SubTotal ELSE 0 END) AS decimal(20,2)) AS OfflineRevenue -- Chỉ cộng tiền offline.
FROM Sales.SalesOrderHeader AS h -- Dùng cùng nguồn với truy vấn đầu.
WHERE h.Status = 5 -- Áp dụng cùng điều kiện trạng thái.
  AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101'; -- Áp dụng cùng kỳ báo cáo.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 16 =====
-- Bài 16 — Đơn, khách và vùng
-- ĐỀ BÀI:
-- Lấy mọi đơn đã giao năm 2024 kèm SalesOrderID, OrderDate, CustomerID, AccountNumber của Customer, TerritoryName, SubTotal. Giữ đơn nếu thiếu vùng; kết quả vẫn một dòng mỗi đơn.
SELECT h.SalesOrderID, h.OrderDate, h.CustomerID, -- Giữ thông tin nhận diện đơn.
    c.AccountNumber, t.Name AS TerritoryName, h.SubTotal -- Thêm tài khoản khách và tên vùng.
FROM Sales.SalesOrderHeader AS h -- Bảng bên trái là danh sách đơn cần giữ.
LEFT JOIN Sales.Customer AS c ON c.CustomerID = h.CustomerID -- Tìm khách, vẫn giữ đơn nếu không khớp.
LEFT JOIN Sales.SalesTerritory AS t ON t.TerritoryID = h.TerritoryID -- Tìm vùng của đơn, không dùng vùng trên Customer.
WHERE h.Status = 5 -- Giữ đơn đã giao.
  AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ lấy năm 2024.
ORDER BY h.SalesOrderID; -- Xem theo mã đơn.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 17 =====
-- Bài 17 — Tên khách hàng
-- ĐỀ BÀI:
-- Hiển thị đủ Customer với CustomerID, AccountNumber, PersonID, StoreID, CustomerName. Nếu có StoreID thì dùng Store.Name; nếu không thì ghép FirstName, MiddleName, LastName, xử lý MiddleName NULL; nếu không có tên thì dùng `Unknown`. Dùng LEFT JOIN và kiểm tra không tăng số dòng.
SELECT c.CustomerID, c.AccountNumber, c.PersonID, c.StoreID, -- Giữ khóa khách và hai khóa liên kết tên.
    CASE -- Chọn nguồn tên theo loại khách.
        WHEN c.StoreID IS NOT NULL THEN COALESCE(s.Name, N'Unknown') -- Có StoreID thì ưu tiên tên cửa hàng.
        ELSE COALESCE(NULLIF(CONCAT_WS(N' ', p.FirstName, p.MiddleName, p.LastName), N''), N'Unknown') -- Ghép tên người, xử lý thiếu tên.
    END AS CustomerName -- Đặt tên chung cho tên khách.
FROM Sales.Customer AS c -- Mọi khách hàng đều phải được giữ.
LEFT JOIN Person.Person AS p ON p.BusinessEntityID = c.PersonID -- Nối người bằng PersonID, không phải CustomerID.
LEFT JOIN Sales.Store AS s ON s.BusinessEntityID = c.StoreID -- Nối cửa hàng bằng StoreID.
ORDER BY c.CustomerID; -- Sắp mã khách tăng dần.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 18 =====
-- Bài 18 — Chi tiết bán hàng
-- ĐỀ BÀI:
-- JOIN header, detail, Product, chỉ lấy đơn đã giao năm 2024. Trả SalesOrderID, SalesOrderDetailID, OrderDate, CustomerID, ProductID, ProductName, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal. Thêm cột tự tính thành tiền để so với LineTotal.
SELECT h.SalesOrderID, d.SalesOrderDetailID, h.OrderDate, h.CustomerID, -- Xác định đơn và dòng chi tiết.
    d.ProductID, p.Name AS ProductName, -- Thêm mã và tên sản phẩm.
    d.OrderQty, d.UnitPrice, d.UnitPriceDiscount, d.LineTotal, -- Hiển thị số lượng, giá, giảm và thành tiền lưu sẵn.
    CAST(d.OrderQty * CAST(d.UnitPrice AS decimal(19,4)) * (1.0 - CAST(d.UnitPriceDiscount AS decimal(5,4))) AS decimal(28,6)) AS CalculatedLineTotal -- Tính tiền bằng decimal để tránh phép nhân money làm tròn sớm.
FROM Sales.SalesOrderHeader AS h -- Bắt đầu với thông tin cấp đơn.
INNER JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID -- Một đơn nối được nhiều dòng chi tiết.
INNER JOIN Production.Product AS p ON p.ProductID = d.ProductID -- Tra tên của sản phẩm đã bán.
WHERE h.Status = 5 -- Chỉ lấy đơn đã giao.
  AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Áp dụng năm báo cáo trên header.
ORDER BY h.SalesOrderID, d.SalesOrderDetailID; -- Sắp bằng khóa đầy đủ của dòng hàng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 19 =====
-- Bài 19 — Cây danh mục
-- ĐỀ BÀI:
-- Hiển thị đủ sản phẩm với ProductID, ProductName, SubcategoryName, CategoryName. Sản phẩm thiếu phân loại vẫn có mặt, tên phân loại hiển thị `Chưa phân loại`. Dùng alias để phân biệt ba cột Name.
SELECT p.ProductID, p.Name AS ProductName, -- Hiển thị sản phẩm gốc.
    COALESCE(ps.Name, N'Chưa phân loại') AS SubcategoryName, -- Thay tên danh mục con còn thiếu.
    COALESCE(pc.Name, N'Chưa phân loại') AS CategoryName -- Thay tên danh mục chính còn thiếu.
FROM Production.Product AS p -- Product là tập phải giữ đủ.
LEFT JOIN Production.ProductSubcategory AS ps ON ps.ProductSubcategoryID = p.ProductSubcategoryID -- Tra danh mục con nếu có.
LEFT JOIN Production.ProductCategory AS pc ON pc.ProductCategoryID = ps.ProductCategoryID -- Tra tiếp danh mục chính nếu có.
ORDER BY p.ProductID; -- Sắp theo sản phẩm.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 20 =====
-- Bài 20 — Khách có 0 đơn trong năm
-- ĐỀ BÀI:
-- Trả đủ 19.820 Customer, kèm số đơn đã giao năm 2024 và SUM(SubTotal). Khách không mua trong năm có cả hai chỉ tiêu bằng 0. Không JOIN detail nếu chưa cần thông tin sản phẩm.
SELECT c.CustomerID, -- Một dòng đầu ra cho mỗi khách.
    COUNT(h.SalesOrderID) AS OrderCount, -- Chỉ đếm những đơn thật sự ghép được.
    CAST(COALESCE(SUM(h.SubTotal), 0) AS decimal(20,2)) AS Revenue -- Không có đơn thì hiển thị tiền bằng 0.
FROM Sales.Customer AS c -- Giữ toàn bộ danh sách khách.
LEFT JOIN Sales.SalesOrderHeader AS h -- Nối đơn nhưng không loại khách thiếu đơn.
    ON h.CustomerID = c.CustomerID -- Ghép theo đúng khóa khách.
   AND h.Status = 5 -- Chỉ cho đơn đã giao tham gia nối.
   AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ ghép đơn trong năm 2024.
GROUP BY c.CustomerID -- Gom các đơn đã ghép về một dòng mỗi khách.
ORDER BY c.CustomerID; -- Sắp mã khách tăng dần.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 21 =====
-- Bài 21 — Khách chưa từng đặt đơn
-- ĐỀ BÀI:
-- Dùng LEFT JOIN tìm khách không có bất kỳ đơn nào trên toàn bộ lịch sử, bất kể Status. So sánh ý nghĩa với số đơn bằng 0 ở bài 20.
SELECT c.CustomerID, c.PersonID, c.StoreID -- Giữ thông tin để biết khách là người hay cửa hàng.
FROM Sales.Customer AS c -- Xét mọi tài khoản khách hàng.
LEFT JOIN Sales.SalesOrderHeader AS h ON h.CustomerID = c.CustomerID -- Tìm bất kỳ đơn nào của khách.
WHERE h.SalesOrderID IS NULL -- Chỉ giữ khách hoàn toàn không có đơn ghép được.
ORDER BY c.CustomerID; -- Sắp danh sách khách chưa đặt hàng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 22 =====
-- Bài 22 — Sản phẩm chưa bán
-- ĐỀ BÀI:
-- Tìm sản phẩm chưa xuất hiện trong đơn đã giao nào trên toàn bộ lịch sử. Dùng LEFT JOIN với tập ProductID đã bán; giữ cả sản phẩm hoàn toàn chưa có detail.
;WITH SoldProducts AS ( -- Đặt tên tập sản phẩm từng bán qua đơn đã giao.
    SELECT DISTINCT d.ProductID -- Mỗi sản phẩm đã bán chỉ giữ một mã.
    FROM Sales.SalesOrderDetail AS d -- Đọc các dòng hàng đã xuất hiện trong đơn.
    INNER JOIN Sales.SalesOrderHeader AS h ON h.SalesOrderID = d.SalesOrderID -- Tra trạng thái của từng đơn.
    WHERE h.Status = 5 -- Xét toàn bộ lịch sử đơn đã giao.
) -- Kết thúc định nghĩa tập trung gian.
SELECT p.ProductID, p.Name AS ProductName -- Lấy sản phẩm chưa từng bán.
FROM Production.Product AS p -- Giữ tất cả sản phẩm ban đầu.
LEFT JOIN SoldProducts AS sp ON sp.ProductID = p.ProductID -- Tìm xem sản phẩm có trong tập đã bán không.
WHERE sp.ProductID IS NULL -- Không ghép được nghĩa là chưa bán qua đơn đã giao.
ORDER BY p.ProductID; -- Sắp theo mã sản phẩm.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 23 =====
-- Bài 23 — Doanh thu danh mục
-- ĐỀ BÀI:
-- Năm 2024, tính ProductCategoryID, CategoryName, số lượng bán và SUM(LineTotal). Giữ mọi danh mục, không phát sinh là 0. Kiểm tra riêng có dòng bán nào thiếu danh mục không để tránh bỏ sót khi đối soát tổng.
;WITH CategorySales AS ( -- Tạo tập bán hàng tổng hợp theo danh mục.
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

SELECT COUNT(*) AS UnclassifiedDetailRows, -- Đếm riêng các dòng bán không có danh mục chính.
    COALESCE(SUM(d.LineTotal), 0) AS UnclassifiedRevenue -- Tổng tiền không được gán danh mục.
FROM Sales.SalesOrderHeader AS h -- Đọc đơn để áp dụng cùng phạm vi báo cáo.
INNER JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID -- Lấy chi tiết bán.
INNER JOIN Production.Product AS p ON p.ProductID = d.ProductID -- Tìm sản phẩm.
LEFT JOIN Production.ProductSubcategory AS ps ON ps.ProductSubcategoryID = p.ProductSubcategoryID -- Cho phép sản phẩm thiếu danh mục con.
LEFT JOIN Production.ProductCategory AS pc ON pc.ProductCategoryID = ps.ProductCategoryID -- Kiểm tra danh mục chính có tồn tại không.
WHERE h.Status = 5 -- Chỉ đơn đã giao.
  AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Cùng năm 2024.
  AND pc.ProductCategoryID IS NULL; -- Chỉ giữ dòng hàng chưa có danh mục chính.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 24 =====
-- Bài 24 — Doanh thu vùng
-- ĐỀ BÀI:
-- Năm 2024, trả đủ SalesTerritory với TerritoryID, Name, CountryRegionCode, [Group], số đơn đã giao và SUM(SubTotal). Vùng không có đơn hiển thị 0. Tính từ header để tránh nhân lặp tiền đơn.
SELECT t.TerritoryID, t.Name AS TerritoryName, t.CountryRegionCode, t.[Group], -- Chọn thuộc tính vùng.
    COUNT(h.SalesOrderID) AS OrderCount, -- Đếm đơn thật sự ghép được trong vùng.
    CAST(COALESCE(SUM(h.SubTotal), 0) AS decimal(20,2)) AS Revenue -- Cộng tiền header đúng một lần mỗi đơn.
FROM Sales.SalesTerritory AS t -- Giữ mọi vùng trong danh mục vùng.
LEFT JOIN Sales.SalesOrderHeader AS h -- Ghép đơn, không loại vùng không có đơn.
    ON h.TerritoryID = t.TerritoryID -- Dùng vùng ghi nhận trên đơn.
   AND h.Status = 5 -- Chỉ ghép đơn đã giao.
   AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ ghép đơn năm 2024.
GROUP BY t.TerritoryID, t.Name, t.CountryRegionCode, t.[Group] -- Gom theo vùng và các thuộc tính hiển thị.
ORDER BY t.TerritoryID; -- Sắp theo mã vùng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 25 =====
-- Bài 25 — Giá trên trung bình
-- ĐỀ BÀI:
-- Tìm sản phẩm có ListPrice cao hơn trung bình ListPrice của các sản phẩm có ListPrice > 0. Ghi rõ tập tính trung bình, không để giá 0 làm đổi ý nghĩa so sánh.
SELECT p.ProductID, p.Name, p.ListPrice -- Trả sản phẩm vượt giá trung bình.
FROM Production.Product AS p -- Đây là tập sản phẩm cần xét từng dòng.
WHERE p.ListPrice > ( -- So giá dòng ngoài với một giá trị do subquery trả về.
    SELECT AVG(CAST(p2.ListPrice AS decimal(19,4))) -- Tính giá trung bình với kiểu decimal.
    FROM Production.Product AS p2 -- Đọc tập dùng làm mốc so sánh.
    WHERE p2.ListPrice > 0 -- Chỉ đưa giá dương vào mẫu số và tổng tính trung bình.
) -- Kết thúc subquery một giá trị.
ORDER BY p.ListPrice DESC, p.ProductID; -- Giá cao trước, phá hòa bằng mã.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 26 =====
-- Bài 26 — So với danh mục con
-- ĐỀ BÀI:
-- Dùng correlated subquery tìm sản phẩm có giá cao hơn trung bình của chính ProductSubcategoryID đó. Cả sản phẩm đầu ra và tập tính trung bình phải có ListPrice > 0; loại sản phẩm chưa có ProductSubcategoryID.
SELECT p.ProductID, p.Name, p.ProductSubcategoryID, p.ListPrice -- Hiển thị sản phẩm và nhóm so sánh.
FROM Production.Product AS p -- Xét từng sản phẩm ở truy vấn ngoài.
WHERE p.ProductSubcategoryID IS NOT NULL -- Chỉ xét sản phẩm có danh mục con.
  AND p.ListPrice > 0 -- Chỉ xét giá dương ở đầu ra.
  AND p.ListPrice > ( -- Yêu cầu giá lớn hơn trung bình của nhóm tương ứng.
      SELECT AVG(CAST(p2.ListPrice AS decimal(19,4))) -- Tính trung bình các giá đủ điều kiện trong nhóm.
      FROM Production.Product AS p2 -- Tập các sản phẩm dùng để so sánh.
      WHERE p2.ProductSubcategoryID = p.ProductSubcategoryID -- Liên hệ với danh mục con của dòng ngoài.
        AND p2.ListPrice > 0 -- Không đưa giá 0 vào phép tính trung bình.
  ) -- Kết thúc correlated subquery.
ORDER BY p.ProductSubcategoryID, p.ListPrice DESC, p.ProductID; -- Nhóm sản phẩm cùng loại để xem.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 27 =====
-- Bài 27 — EXISTS
-- ĐỀ BÀI:
-- Tìm khách đã mua ít nhất một sản phẩm thuộc danh mục `Bikes` năm 2024 qua đơn đã giao. Mỗi CustomerID xuất hiện một lần dù mua nhiều xe hoặc nhiều đơn.
SELECT c.CustomerID -- Mỗi dòng ngoài là một khách duy nhất.
FROM Sales.Customer AS c -- Đọc danh sách khách cần kiểm tra.
WHERE EXISTS ( -- Chỉ giữ khách có ít nhất một giao dịch phù hợp bên trong.
    SELECT 1 -- Không cần trả dữ liệu dòng hàng, chỉ cần xác nhận tồn tại.
    FROM Sales.SalesOrderHeader AS h -- Bắt đầu từ các đơn.
    INNER JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID -- Đi tới sản phẩm trong đơn.
    INNER JOIN Production.Product AS p ON p.ProductID = d.ProductID -- Tìm phân loại sản phẩm.
    INNER JOIN Production.ProductSubcategory AS ps ON ps.ProductSubcategoryID = p.ProductSubcategoryID -- Đi lên danh mục con.
    INNER JOIN Production.ProductCategory AS pc ON pc.ProductCategoryID = ps.ProductCategoryID -- Đi lên danh mục chính.
    WHERE h.CustomerID = c.CustomerID -- Chỉ kiểm tra đơn của khách đang xét bên ngoài.
      AND h.Status = 5 -- Chỉ đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ đơn năm 2024.
      AND pc.Name = N'Bikes' -- Chỉ cần một mặt hàng thuộc danh mục Bikes.
) -- Kết thúc điều kiện tồn tại.
ORDER BY c.CustomerID; -- Sắp khách tăng dần.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 28 =====
-- Bài 28 — NOT EXISTS
-- ĐỀ BÀI:
-- Tìm khách không có đơn đã giao năm 2024 bằng NOT EXISTS. Đối chiếu với các dòng số đơn 0 ở bài 20; giải thích vì sao khác khách chưa từng đặt đơn ở bài 21.
SELECT c.CustomerID -- Lấy khách không có giao dịch trong kỳ yêu cầu.
FROM Sales.Customer AS c -- Xét toàn bộ khách hàng.
WHERE NOT EXISTS ( -- Giữ khách khi tập con không có dòng nào.
    SELECT 1 -- Chỉ kiểm tra tồn tại, không lấy dữ liệu đơn.
    FROM Sales.SalesOrderHeader AS h -- Nguồn đơn hàng.
    WHERE h.CustomerID = c.CustomerID -- Giới hạn đơn của đúng khách ở ngoài.
      AND h.Status = 5 -- Đơn phải đã giao mới được coi là có mua trong bài.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Phạm vi riêng năm 2024.
) -- Kết thúc kiểm tra không tồn tại.
ORDER BY c.CustomerID; -- Sắp theo mã khách.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 29 =====
-- Bài 29 — Đơn lớn hơn trung bình
-- ĐỀ BÀI:
-- Trong các đơn đã giao năm 2024, tìm đơn có SubTotal lớn hơn SubTotal trung bình của chính tập đó. Trả SalesOrderID, OrderDate, CustomerID, SubTotal.
;WITH Orders2024 AS ( -- Đặt tên tập đơn phù hợp để dùng lại trong cùng câu lệnh.
    SELECT h.SalesOrderID, h.OrderDate, h.CustomerID, h.SubTotal -- Chỉ giữ cột cần cho bài.
    FROM Sales.SalesOrderHeader AS h -- Đọc dữ liệu cấp đơn.
    WHERE h.Status = 5 -- Giới hạn đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn năm 2024.
) -- Kết thúc CTE, câu SELECT sau phải dùng ngay tập này.
SELECT o.SalesOrderID, o.OrderDate, o.CustomerID, o.SubTotal -- Trả thông tin đơn vượt trung bình.
FROM Orders2024 AS o -- Tập đơn ngoài đã có cùng phạm vi chuẩn.
WHERE o.SubTotal > (SELECT AVG(CAST(a.SubTotal AS decimal(19,4))) FROM Orders2024 AS a) -- So với trung bình của chính tập đó.
ORDER BY o.SubTotal DESC, o.SalesOrderID; -- Xếp đơn giá trị lớn trước.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 30 =====
-- Bài 30 — Top khách
-- ĐỀ BÀI:
-- Dùng CTE hoặc derived table tổng hợp SubTotal theo CustomerID năm 2024, lấy đúng 10 khách doanh thu cao nhất. Phá hòa bằng CustomerID nhỏ hơn. Ghép tên theo quy tắc bài 17 sau khi tổng hợp.
;WITH CustomerRevenue AS ( -- Bước 1: tính tiền từng khách trong năm.
    SELECT h.CustomerID, SUM(h.SubTotal) AS Revenue -- Giữ doanh thu chưa làm tròn để xếp hạng.
    FROM Sales.SalesOrderHeader AS h -- Đọc nguồn một dòng mỗi đơn.
    WHERE h.Status = 5 -- Chỉ lấy đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Kỳ năm 2024.
    GROUP BY h.CustomerID -- Gom về một dòng mỗi khách.
), TopCustomers AS ( -- Bước 2: chọn đúng 10 khách sau tổng hợp.
    SELECT TOP (10) cr.CustomerID, cr.Revenue -- Lấy 10 dòng cần tra tên.
    FROM CustomerRevenue AS cr -- Nguồn đã có doanh thu khách.
    ORDER BY cr.Revenue DESC, cr.CustomerID ASC -- Phá hòa bằng mã nhỏ hơn, không dùng WITH TIES.
) -- Kết thúc các CTE.
SELECT tc.CustomerID, -- Hiển thị khách thuộc top.
    CASE WHEN c.StoreID IS NOT NULL THEN COALESCE(s.Name, N'Unknown') -- Ưu tiên tên cửa hàng.
         ELSE COALESCE(NULLIF(CONCAT_WS(N' ', p.FirstName, p.MiddleName, p.LastName), N''), N'Unknown') END AS CustomerName, -- Nếu không thì ghép tên người.
    CAST(tc.Revenue AS decimal(20,2)) AS Revenue -- Chỉ làm tròn tiền khi xuất cuối.
FROM TopCustomers AS tc -- Chỉ tra tên cho 10 khách đã chọn.
LEFT JOIN Sales.Customer AS c ON c.CustomerID = tc.CustomerID -- Tìm các khóa PersonID/StoreID.
LEFT JOIN Person.Person AS p ON p.BusinessEntityID = c.PersonID -- Tìm tên người.
LEFT JOIN Sales.Store AS s ON s.BusinessEntityID = c.StoreID -- Tìm tên cửa hàng.
ORDER BY tc.Revenue DESC, tc.CustomerID; -- Cần ORDER BY ngoài vì thứ tự trong CTE không đảm bảo thứ tự kết quả cuối.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 31 =====
-- Bài 31 — UNION và UNION ALL
-- ĐỀ BÀI:
-- Tập A là CustomerID mua qua đơn đã giao năm 2023; tập B tương tự cho năm 2024. Mỗi tập không trùng nội bộ. Ghép bằng UNION rồi UNION ALL; giải thích chênh lệch số dòng theo khách mua cả hai năm.
;WITH A AS ( -- Định nghĩa tập khách năm 2023.
    SELECT DISTINCT h.CustomerID -- Mỗi khách xuất hiện tối đa một lần trong tập A.
    FROM Sales.SalesOrderHeader AS h -- Đọc đơn hàng.
    WHERE h.Status = 5 AND h.OrderDate >= '20230101' AND h.OrderDate < '20240101' -- Lọc năm 2023, đã giao.
), B AS ( -- Định nghĩa tập khách năm 2024.
    SELECT DISTINCT h.CustomerID -- Loại trùng khách trong tập B.
    FROM Sales.SalesOrderHeader AS h -- Đọc cùng bảng đơn hàng.
    WHERE h.Status = 5 AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Lọc năm 2024, đã giao.
) -- Hai tập chỉ tồn tại cho câu ghép phía dưới.
SELECT CustomerID FROM A -- Đưa khách năm 2023 vào kết quả.
UNION -- Loại trùng giữa hai tập.
SELECT CustomerID FROM B -- Đưa thêm khách năm 2024.
ORDER BY CustomerID; -- Sắp danh sách hợp nhất.

;WITH A AS ( -- Khai báo lại vì CTE trước đã hết phạm vi.
    SELECT DISTINCT h.CustomerID -- Một dòng mỗi khách trong năm 2023.
    FROM Sales.SalesOrderHeader AS h -- Nguồn đơn hàng.
    WHERE h.Status = 5 AND h.OrderDate >= '20230101' AND h.OrderDate < '20240101' -- Phạm vi của A.
), B AS ( -- Khai báo lại tập năm 2024.
    SELECT DISTINCT h.CustomerID -- Một dòng mỗi khách trong năm 2024.
    FROM Sales.SalesOrderHeader AS h -- Nguồn đơn hàng.
    WHERE h.Status = 5 AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Phạm vi của B.
) -- Kết thúc hai định nghĩa tập.
SELECT CustomerID FROM A -- Giữ khách từ tập đầu.
UNION ALL -- Giữ cả các lần xuất hiện trùng giữa hai năm.
SELECT CustomerID FROM B -- Ghép tiếp khách của tập sau.
ORDER BY CustomerID; -- Khách mua cả hai năm sẽ có hai dòng cạnh nhau.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 32 =====
-- Bài 32 — Thời gian giao
-- ĐỀ BÀI:
-- Trên toàn bộ lịch sử đơn đã giao có ShipDate, tính DATEDIFF theo ngày từ OrderDate đến ShipDate. Tìm mọi đơn có số ngày lớn nhất. Giải thích vì sao không dùng ModifiedDate thay OrderDate.
;WITH ShippingDays AS ( -- Tính số ngày giao của các đơn phù hợp.
    SELECT h.SalesOrderID, h.OrderDate, h.ShipDate, -- Giữ khóa và hai mốc ngày.
        DATEDIFF(day, h.OrderDate, h.ShipDate) AS DaysToShip -- Đếm khoảng cách theo ranh giới ngày.
    FROM Sales.SalesOrderHeader AS h -- Nguồn đơn hàng toàn bộ lịch sử.
    WHERE h.Status = 5 AND h.ShipDate IS NOT NULL -- Chỉ đơn đã giao có ngày giao để tính.
) -- Kết thúc CTE số ngày.
SELECT sd.SalesOrderID, sd.OrderDate, sd.ShipDate, sd.DaysToShip -- Hiển thị các đơn lâu nhất.
FROM ShippingDays AS sd -- Xét từng đơn đã có số ngày.
WHERE sd.DaysToShip = (SELECT MAX(x.DaysToShip) FROM ShippingDays AS x) -- Giữ mọi đơn đạt giá trị lớn nhất.
ORDER BY sd.SalesOrderID; -- Sắp mã để dễ tra cứu các đồng hạng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 33 =====
-- Bài 33 — Đơn mới nhất mỗi khách
-- ĐỀ BÀI:
-- Dùng ROW_NUMBER lấy đúng một đơn đã giao mới nhất mỗi khách trên toàn bộ lịch sử. Nếu cùng OrderDate, chọn SalesOrderID lớn hơn. Trả CustomerID, SalesOrderID, OrderDate, SubTotal; không cần bổ sung khách chưa có đơn.
;WITH RankedOrders AS ( -- Đánh số các đơn trong từng khách.
    SELECT h.CustomerID, h.SalesOrderID, h.OrderDate, h.SubTotal, -- Giữ cột cần trả về.
        ROW_NUMBER() OVER ( -- Tạo số thứ tự không trùng trong từng nhóm.
            PARTITION BY h.CustomerID -- Bắt đầu lại từ 1 cho mỗi khách.
            ORDER BY h.OrderDate DESC, h.SalesOrderID DESC -- Mới nhất trước, cùng ngày chọn mã lớn hơn.
        ) AS rn -- Đặt tên số thứ tự để lọc ở truy vấn ngoài.
    FROM Sales.SalesOrderHeader AS h -- Xét toàn bộ lịch sử.
    WHERE h.Status = 5 -- Chỉ xếp các đơn đã giao.
) -- Kết thúc bước đánh số.
SELECT r.CustomerID, r.SalesOrderID, r.OrderDate, r.SubTotal -- Trả đúng thông tin đề yêu cầu.
FROM RankedOrders AS r -- Đọc các đơn đã có thứ tự.
WHERE r.rn = 1 -- Chỉ giữ đơn đứng đầu của mỗi khách.
ORDER BY r.CustomerID; -- Sắp danh sách theo khách.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 34 =====
-- Bài 34 — Xếp hạng sản phẩm
-- ĐỀ BÀI:
-- Tổng hợp LineTotal năm 2024 cho từng sản phẩm có danh mục chính; sản phẩm chưa bán có doanh thu 0. DENSE_RANK theo doanh thu giảm dần trong mỗi ProductCategoryID, lấy hạng <= 3. Giữ đồng hạng, không thêm ProductID vào biểu thức xếp hạng. Loại sản phẩm chưa phân loại khỏi bài này.
;WITH ProductSales AS ( -- Bước 1: tính doanh thu từng sản phẩm trong kỳ.
    SELECT d.ProductID, SUM(d.LineTotal) AS Revenue -- Giữ tổng chưa làm tròn để phân hạng.
    FROM Sales.SalesOrderHeader AS h -- Nguồn lọc ngày/trạng thái.
    INNER JOIN Sales.SalesOrderDetail AS d ON d.SalesOrderID = h.SalesOrderID -- Lấy dòng hàng của đơn.
    WHERE h.Status = 5 -- Chỉ đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Năm 2024.
    GROUP BY d.ProductID -- Một dòng doanh thu cho mỗi sản phẩm đã bán.
), ClassifiedProducts AS ( -- Bước 2: bổ sung sản phẩm chưa bán, chỉ giữ sản phẩm có danh mục.
    SELECT p.ProductID, p.Name AS ProductName, pc.ProductCategoryID, pc.Name AS CategoryName, -- Giữ mã/tên sản phẩm và danh mục.
        COALESCE(s.Revenue, 0) AS Revenue -- Sản phẩm chưa bán được tính doanh thu 0.
    FROM Production.Product AS p -- Bắt đầu từ mọi sản phẩm.
    INNER JOIN Production.ProductSubcategory AS ps ON ps.ProductSubcategoryID = p.ProductSubcategoryID -- Loại sản phẩm thiếu danh mục con.
    INNER JOIN Production.ProductCategory AS pc ON pc.ProductCategoryID = ps.ProductCategoryID -- Chỉ giữ danh mục chính hợp lệ.
    LEFT JOIN ProductSales AS s ON s.ProductID = p.ProductID -- Giữ cả sản phẩm chưa phát sinh bán.
), RankedProducts AS ( -- Bước 3: xếp hạng trong từng danh mục chính.
    SELECT cp.*, -- Giữ các cột từ tập sản phẩm đã chuẩn bị.
        DENSE_RANK() OVER (PARTITION BY cp.ProductCategoryID ORDER BY cp.Revenue DESC) AS RevenueRank -- Bằng doanh thu thì cùng hạng.
    FROM ClassifiedProducts AS cp -- Đầu vào đã một dòng mỗi sản phẩm.
) -- Kết thúc chuỗi CTE.
SELECT r.ProductCategoryID, r.CategoryName, r.ProductID, r.ProductName, -- Trả sản phẩm và danh mục.
    CAST(r.Revenue AS decimal(20,2)) AS Revenue, r.RevenueRank -- Làm tròn tiền sau khi xếp hạng.
FROM RankedProducts AS r -- Đọc tập đã có hạng.
WHERE r.RevenueRank <= 3 -- Giữ ba mức doanh thu cao nhất, bao gồm đồng hạng.
ORDER BY r.ProductCategoryID, r.RevenueRank, r.ProductID; -- Thêm mã ở ORDER BY ngoài để hiển thị ổn định.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 35 =====
-- Bài 35 — Doanh thu lũy kế
-- ĐỀ BÀI:
-- Dùng CTE tổng hợp SubTotal theo 12 tháng năm 2024, sau đó SUM OVER tính lũy kế từ đầu năm. Ghi rõ khung `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, sắp xếp bằng ngày đầu tháng.
;WITH MonthlyRevenue AS ( -- Tổng hợp doanh thu cấp tháng trước khi dùng window.
    SELECT DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) AS MonthStart, -- Khóa tháng có đủ năm.
        SUM(h.SubTotal) AS Revenue -- Giữ tiền chưa làm tròn cho phép cộng lũy kế.
    FROM Sales.SalesOrderHeader AS h -- Nguồn cấp đơn.
    WHERE h.Status = 5 -- Chỉ tính đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ năm 2024.
    GROUP BY DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) -- Tạo một dòng mỗi tháng.
) -- Kết thúc tập doanh thu tháng.
SELECT m.MonthStart, CAST(m.Revenue AS decimal(20,2)) AS Revenue, -- Hiển thị doanh thu từng tháng.
    CAST(SUM(m.Revenue) OVER ( -- Cộng doanh thu trên cửa sổ các tháng.
        ORDER BY m.MonthStart -- Cộng theo thời gian tăng dần.
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW -- Từ tháng đầu đến đúng dòng hiện tại.
    ) AS decimal(20,2)) AS CumulativeRevenue -- Định dạng tổng lũy kế khi xuất.
FROM MonthlyRevenue AS m -- Đọc tập có một dòng/tháng.
ORDER BY m.MonthStart; -- Hiển thị tháng theo thời gian.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 36 =====
-- Bài 36 — Tăng trưởng tháng
-- ĐỀ BÀI:
-- Từ doanh thu tháng năm 2024, dùng LAG lấy tháng trước, tính chênh lệch và phần trăm tăng/giảm. Tháng 01 trả NULL vì chỉ xét năm 2024; mẫu số bằng 0 cũng trả NULL bằng NULLIF.
;WITH MonthlyRevenue AS ( -- Tạo doanh thu từng tháng trong năm.
    SELECT DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) AS MonthStart, -- Khóa tháng.
        SUM(h.SubTotal) AS Revenue -- Tổng tiền tháng chưa làm tròn.
    FROM Sales.SalesOrderHeader AS h -- Nguồn cấp đơn.
    WHERE h.Status = 5 -- Chỉ đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn tập xếp thứ tự ở năm 2024.
    GROUP BY DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) -- Gom theo tháng.
), WithPrevious AS ( -- Thêm cột doanh thu tháng trước vào từng dòng.
    SELECT m.MonthStart, m.Revenue, -- Giữ tháng và doanh thu hiện tại.
        LAG(m.Revenue) OVER (ORDER BY m.MonthStart) AS PreviousRevenue -- Lấy doanh thu dòng tháng liền trước.
    FROM MonthlyRevenue AS m -- Đầu vào có đủ 12 tháng trong dataset này.
) -- Kết thúc bước lấy giá trị trước.
SELECT w.MonthStart, -- Hiển thị tháng báo cáo.
    CAST(w.Revenue AS decimal(20,2)) AS Revenue, -- Tiền tháng hiện tại.
    CAST(w.PreviousRevenue AS decimal(20,2)) AS PreviousRevenue, -- Tiền tháng trước, tháng đầu là NULL.
    CAST(w.Revenue - w.PreviousRevenue AS decimal(20,2)) AS RevenueChange, -- Tính chênh lệch tuyệt đối.
    CAST(100.0 * (w.Revenue - w.PreviousRevenue) / NULLIF(w.PreviousRevenue, 0) AS decimal(20,2)) AS GrowthPercent -- Chia mẫu số an toàn và chuyển thành phần trăm.
FROM WithPrevious AS w -- Đọc dữ liệu đã có cột tháng trước.
ORDER BY w.MonthStart; -- Sắp tăng dần theo tháng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 37 =====
-- Bài 37 — Tỷ trọng vùng
-- ĐỀ BÀI:
-- Từ bài 24, dùng SUM OVER tính tổng doanh thu các vùng và tỷ trọng mỗi vùng. Dùng số chưa làm tròn; tổng tỷ trọng trước làm tròn bằng 100% nếu toàn bộ đơn trong phạm vi đã có vùng.
;WITH TerritoryRevenue AS ( -- Tổng hợp như bài 24 nhưng giữ tiền chưa làm tròn.
    SELECT t.TerritoryID, t.Name AS TerritoryName, -- Giữ mã và tên mọi vùng.
        COALESCE(SUM(h.SubTotal), 0) AS Revenue -- Cộng tiền, không có đơn thì 0.
    FROM Sales.SalesTerritory AS t -- Bảng vùng được giữ đủ.
    LEFT JOIN Sales.SalesOrderHeader AS h ON h.TerritoryID = t.TerritoryID -- Ghép theo vùng trên đơn.
       AND h.Status = 5 -- Chỉ ghép đơn đã giao.
       AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ ghép đơn năm 2024.
    GROUP BY t.TerritoryID, t.Name -- Một dòng mỗi vùng.
) -- Kết thúc tổng hợp vùng.
SELECT r.TerritoryID, r.TerritoryName, -- Trả vùng báo cáo.
    CAST(r.Revenue AS decimal(20,2)) AS Revenue, -- Hiển thị doanh thu vùng.
    CAST(SUM(r.Revenue) OVER () AS decimal(20,2)) AS AllTerritoriesRevenue, -- Tổng doanh thu tất cả vùng được lặp để đối chiếu.
    CAST(100.0 * r.Revenue / NULLIF(SUM(r.Revenue) OVER (), 0) AS decimal(10,2)) AS RevenueSharePercent -- Tỷ trọng vùng trên toàn bộ vùng.
FROM TerritoryRevenue AS r -- Đọc các dòng vùng đã tổng hợp.
ORDER BY r.TerritoryID; -- Sắp mã vùng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 38 =====
-- Bài 38 — Chuyển dòng thành cột
-- ĐỀ BÀI:
-- Tạo báo cáo SubTotal năm 2024, mỗi dòng một TerritoryID/Name, cột từ tháng 01 đến 12. Giữ đủ 10 vùng, ô không phát sinh là 0. Dùng PIVOT hoặc SUM(CASE...).
SELECT t.TerritoryID, t.Name AS TerritoryName, -- Một dòng cho mỗi vùng.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 1 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M01, -- Doanh thu tháng 01.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 2 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M02, -- Doanh thu tháng 02.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 3 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M03, -- Doanh thu tháng 03.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 4 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M04, -- Doanh thu tháng 04.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 5 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M05, -- Doanh thu tháng 05.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 6 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M06, -- Doanh thu tháng 06.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 7 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M07, -- Doanh thu tháng 07.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 8 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M08, -- Doanh thu tháng 08.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 9 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M09, -- Doanh thu tháng 09.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 10 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M10, -- Doanh thu tháng 10.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 11 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M11, -- Doanh thu tháng 11.
    CAST(COALESCE(SUM(CASE WHEN MONTH(h.OrderDate) = 12 THEN h.SubTotal ELSE 0 END), 0) AS decimal(20,2)) AS M12 -- Doanh thu tháng 12.
FROM Sales.SalesTerritory AS t -- Giữ mọi vùng dù không có đơn.
LEFT JOIN Sales.SalesOrderHeader AS h ON h.TerritoryID = t.TerritoryID -- Nối vùng với đơn.
   AND h.Status = 5 -- Chỉ tính đơn đã giao.
   AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn năm 2024 tại ON.
GROUP BY t.TerritoryID, t.Name -- Thu gọn về một dòng/vùng.
ORDER BY t.TerritoryID; -- Sắp mã vùng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 39 =====
-- Bài 39 — Báo cáo kinh doanh năm 2024
-- ĐỀ BÀI:
-- - Mỗi tháng một dòng: MonthStart, OrderCount, PurchasingCustomers, Revenue, AOV, UnitsSold.
-- - OrderCount đếm đơn đã giao; PurchasingCustomers đếm CustomerID khác nhau; Revenue dùng SubTotal; AOV = Revenue / OrderCount; UnitsSold là SUM(OrderQty) của các đơn đó.
-- - Tổng hợp detail theo SalesOrderID trước khi JOIN nếu muốn lấy số lượng bán cùng chỉ tiêu header. Mỗi đơn chỉ đóng góp SubTotal một lần.
-- - Giữ đủ 12 tháng; viết 3 nhận xét về tháng doanh thu cao nhất, thấp nhất và sự khác nhau giữa tăng số đơn với tăng AOV.
-- 
-- **Đầu ra:** bảng 12 dòng và nhận xét bằng comment SQL. AOV năm không phải trung bình đơn giản của 12 AOV tháng.
;WITH Months AS ( -- Bước 1: dựng lịch 12 tháng của năm báo cáo.
    SELECT DATEADD(month, v.n, CONVERT(date, '20240101')) AS MonthStart -- Cộng lần lượt 0 đến 11 tháng từ đầu năm.
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11)) AS v(n) -- Tạo 12 số thứ tự tháng.
), OrderUnits AS ( -- Bước 2: thu gọn chi tiết về một dòng mỗi đơn.
    SELECT d.SalesOrderID, SUM(CAST(d.OrderQty AS bigint)) AS UnitsSold -- Cộng số lượng các mặt hàng trong đơn.
    FROM Sales.SalesOrderDetail AS d -- Đọc chi tiết đơn hàng.
    GROUP BY d.SalesOrderID -- Đảm bảo SalesOrderID duy nhất trong tập trung gian này.
), MonthlyStats AS ( -- Bước 3: tính chỉ tiêu theo tháng, không nhân dòng đơn.
    SELECT DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) AS MonthStart, -- Quy đơn về tháng đặt.
        COUNT(*) AS OrderCount, -- Đếm đơn vì mỗi dòng sau JOIN vẫn là một đơn.
        COUNT(DISTINCT h.CustomerID) AS PurchasingCustomers, -- Đếm khách khác nhau trong tháng.
        SUM(h.SubTotal) AS Revenue, -- Mỗi đơn chỉ đóng góp tiền đúng một lần.
        SUM(COALESCE(u.UnitsSold, 0)) AS UnitsSold -- Cộng số lượng đã tổng hợp cấp đơn.
    FROM Sales.SalesOrderHeader AS h -- Nguồn chính có một dòng mỗi đơn.
    LEFT JOIN OrderUnits AS u ON u.SalesOrderID = h.SalesOrderID -- Nối một-một với số lượng từng đơn.
    WHERE h.Status = 5 -- Chỉ tính đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn năm 2024.
    GROUP BY DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) -- Tổng hợp tất cả chỉ tiêu về tháng.
) -- Kết thúc các bước chuẩn bị.
SELECT m.MonthStart, -- Dùng tháng từ lịch để không bỏ tháng trống.
    COALESCE(s.OrderCount, 0) AS OrderCount, -- Tháng không có đơn hiển thị 0.
    COALESCE(s.PurchasingCustomers, 0) AS PurchasingCustomers, -- Tháng không mua hiển thị 0 khách.
    CAST(COALESCE(s.Revenue, 0) AS decimal(20,2)) AS Revenue, -- Hiển thị doanh thu, chỉ làm tròn tại đây.
    CAST(CAST(s.Revenue AS decimal(19,4)) / NULLIF(s.OrderCount, 0) AS decimal(20,2)) AS AOV, -- Chia tổng tiền cho số đơn; tháng 0 đơn có AOV NULL.
    COALESCE(s.UnitsSold, 0) AS UnitsSold -- Hiển thị tổng số lượng đã bán.
FROM Months AS m -- Giữ đủ lịch 12 tháng.
LEFT JOIN MonthlyStats AS s ON s.MonthStart = m.MonthStart -- Ghép chỉ tiêu nếu tháng có giao dịch.
ORDER BY m.MonthStart; -- Báo cáo theo thứ tự thời gian.
-- Nhận xét 1: tháng 06 có doanh thu cao nhất, khoảng 5,063,798.38.
-- Nhận xét 2: tháng 01 có doanh thu thấp nhất, khoảng 2,087,872.46.
-- Nhận xét 3: tháng 11 có 2100 đơn, nhiều hơn 741 đơn tháng 06 nhưng doanh thu thấp hơn; AOV là yếu tố cần xem cùng số đơn.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 40 =====
-- Bài 40 — Khách mới và khách quay lại
-- ĐỀ BÀI:
-- - Từ **toàn bộ lịch sử** đơn đã giao, xác định FirstPurchaseDate từng CustomerID.
-- - Từng tháng năm 2024: khách mới có tháng mua đầu tiên trùng tháng báo cáo; khách quay lại mua trong tháng và đã mua từ tháng trước.
-- - Mỗi khách thuộc đúng một nhóm trong một tháng, bất kể số đơn. Khách chưa mua không được tính.
-- - Kiểm tra NewCustomers + ReturningCustomers = PurchasingCustomers mỗi tháng.
-- 
-- **Đầu ra:** MonthStart, NewCustomers, ReturningCustomers, PurchasingCustomers. Không chỉ lọc năm 2024 trước khi tìm lần mua đầu tiên, vì sẽ coi nhầm khách cũ là khách mới.
;WITH Months AS ( -- Tạo lịch 12 tháng cần báo cáo.
    SELECT DATEADD(month, v.n, CONVERT(date, '20240101')) AS MonthStart -- Sinh ngày đầu từng tháng.
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11)) AS v(n) -- Tạo 12 độ lệch tháng.
), FirstPurchase AS ( -- Tìm lần mua đầu tiên trước khi giới hạn kỳ hoạt động.
    SELECT h.CustomerID, -- Một nhóm cho mỗi khách từng mua.
        DATEFROMPARTS(YEAR(MIN(h.OrderDate)), MONTH(MIN(h.OrderDate)), 1) AS FirstMonth -- Chuẩn hóa ngày mua đầu thành tháng.
    FROM Sales.SalesOrderHeader AS h -- Xét toàn bộ lịch sử đơn.
    WHERE h.Status = 5 -- Chỉ coi đơn đã giao là một lần mua.
    GROUP BY h.CustomerID -- Tìm mốc đầu tiên riêng từng khách.
), CustomerMonths AS ( -- Loại trùng các lần mua trong cùng tháng của cùng khách.
    SELECT DISTINCT h.CustomerID, -- Mỗi cặp khách-tháng được giữ một lần.
        DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) AS MonthStart -- Tháng phát sinh mua hàng.
    FROM Sales.SalesOrderHeader AS h -- Đọc đơn của kỳ hoạt động.
    WHERE h.Status = 5 -- Chỉ đơn đã giao.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Giới hạn tháng cần báo cáo, không giới hạn lịch sử FirstPurchase.
), MonthlyCustomers AS ( -- Phân nhóm mới/quay lại trên tập khách-tháng đã duy nhất.
    SELECT cm.MonthStart, -- Khóa tháng báo cáo.
        SUM(CASE WHEN f.FirstMonth = cm.MonthStart THEN 1 ELSE 0 END) AS NewCustomers, -- Mua lần đầu ngay tháng này.
        SUM(CASE WHEN f.FirstMonth < cm.MonthStart THEN 1 ELSE 0 END) AS ReturningCustomers, -- Từng mua từ tháng trước.
        COUNT(*) AS PurchasingCustomers -- Đếm khách mua trong tháng, không đếm đơn.
    FROM CustomerMonths AS cm -- Mỗi dòng là một khách trong một tháng.
    INNER JOIN FirstPurchase AS f ON f.CustomerID = cm.CustomerID -- Tra tháng mua đầu của chính khách.
    GROUP BY cm.MonthStart -- Gom số khách về tháng.
) -- Kết thúc các CTE phân nhóm.
SELECT m.MonthStart, -- Giữ tháng từ lịch đủ năm.
    COALESCE(mc.NewCustomers, 0) AS NewCustomers, -- Không phát sinh khách mới thì 0.
    COALESCE(mc.ReturningCustomers, 0) AS ReturningCustomers, -- Không phát sinh khách quay lại thì 0.
    COALESCE(mc.PurchasingCustomers, 0) AS PurchasingCustomers -- Không phát sinh khách mua thì 0.
FROM Months AS m -- Giữ đủ 12 tháng.
LEFT JOIN MonthlyCustomers AS mc ON mc.MonthStart = m.MonthStart -- Ghép số khách từng tháng.
ORDER BY m.MonthStart; -- Sắp tháng tăng dần.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 41 =====
-- Bài 41 — RFM với ngày phân tích cố định
-- ĐỀ BÀI:
-- - Khai báo `@AsOfDate DATE = '20250701'`. Dùng toàn bộ đơn đã giao có OrderDate < @AsOfDate.
-- - Mỗi khách từng mua một dòng: CustomerID, LastPurchaseDate, Recency, Frequency, Monetary.
-- - Recency = DATEDIFF theo ngày từ lần mua cuối đến @AsOfDate; Frequency = số đơn; Monetary = SUM(SubTotal).
-- - CASE theo thứ tự: `VIP` nếu Frequency >= 3 và Monetary >= 10000; nếu chưa là VIP và Recency > 180 thì `Cần chăm sóc`; còn lại `Thông thường`.
-- - Thêm tên đại diện khách và đếm khách từng nhóm. Không để Frequency tăng do JOIN detail.
-- 
-- **Đầu ra:** bảng RFM và bảng tổng hợp nhóm. Quy tắc phân nhóm dùng để luyện SQL, không phải mô hình khách hàng đã kiểm chứng cho doanh nghiệp.
DECLARE @AsOfDate date = '20250701'; -- Cố định mốc phân tích là ngày 01/07/2025.
DROP TABLE IF EXISTS #RFMAnswer; -- Xóa kết quả tạm của lần chạy trước trong chính phiên này.
;WITH CustomerRFM AS ( -- Tính ba chỉ số từ dữ liệu cấp đơn.
    SELECT h.CustomerID, MAX(h.OrderDate) AS LastPurchaseDate, -- Lấy ngày mua mới nhất trước mốc phân tích.
        DATEDIFF(day, MAX(h.OrderDate), @AsOfDate) AS Recency, -- Số ngày đã trôi qua từ lần mua cuối.
        COUNT(*) AS Frequency, -- Đếm đơn, không đếm dòng hàng.
        SUM(h.SubTotal) AS Monetary -- Cộng tiền hàng toàn bộ lịch sử trong phạm vi.
    FROM Sales.SalesOrderHeader AS h -- Một dòng nguồn là một đơn, không JOIN detail.
    WHERE h.Status = 5 AND h.OrderDate < @AsOfDate -- Chỉ đơn đã giao, loại giao dịch tại/sau ngày phân tích.
    GROUP BY h.CustomerID -- Tổng hợp về một dòng/khách.
), SegmentedRFM AS ( -- Áp dụng quy tắc phân nhóm trên chỉ số đã tính.
    SELECT r.*, -- Giữ mã khách, ngày cuối và ba chỉ số RFM.
        CASE -- Ưu tiên điều kiện đầu tiên đúng.
            WHEN r.Frequency >= 3 AND r.Monetary >= 10000 THEN N'VIP' -- Nhóm VIP được xét trước, kể cả Recency lớn.
            WHEN r.Recency > 180 THEN N'Cần chăm sóc' -- Chỉ tới đây nếu chưa là VIP.
            ELSE N'Thông thường' -- Các khách còn lại.
        END AS CustomerSegment -- Đặt tên nhãn phân nhóm.
    FROM CustomerRFM AS r -- Đọc chỉ số đã tổng hợp.
) -- Kết thúc CTE phân nhóm.
SELECT r.CustomerID, -- Chọn khóa khách cho bảng kết quả.
    CASE WHEN c.StoreID IS NOT NULL THEN COALESCE(s.Name, N'Unknown') -- Ưu tiên tên cửa hàng.
         ELSE COALESCE(NULLIF(CONCAT_WS(N' ', p.FirstName, p.MiddleName, p.LastName), N''), N'Unknown') END AS CustomerName, -- Nếu không có StoreID thì ghép tên người.
    r.LastPurchaseDate, r.Recency, r.Frequency, r.Monetary, r.CustomerSegment -- Giữ tiền thô để không làm tròn trước phân nhóm.
INTO #RFMAnswer -- Lưu tập kết quả vào bảng tạm để dùng ở hai SELECT tiếp theo.
FROM SegmentedRFM AS r -- Mỗi dòng là một khách đã phân nhóm.
LEFT JOIN Sales.Customer AS c ON c.CustomerID = r.CustomerID -- Tìm các khóa liên kết tên.
LEFT JOIN Person.Person AS p ON p.BusinessEntityID = c.PersonID -- Tra tên người nếu có.
LEFT JOIN Sales.Store AS s ON s.BusinessEntityID = c.StoreID; -- Tra tên cửa hàng nếu có.

SELECT a.CustomerID, a.CustomerName, a.LastPurchaseDate, a.Recency, a.Frequency, -- Xem chi tiết R/F và thông tin khách.
    CAST(a.Monetary AS decimal(20,2)) AS Monetary, a.CustomerSegment -- Chỉ làm tròn tiền khi hiển thị cuối.
FROM #RFMAnswer AS a -- Đọc kết quả tạm đã tính một lần.
ORDER BY a.CustomerID; -- Sắp theo mã khách.

SELECT a.CustomerSegment, COUNT(*) AS CustomerCount -- Đếm số khách trong từng nhóm.
FROM #RFMAnswer AS a -- Cùng một bảng kết quả với bảng chi tiết.
GROUP BY a.CustomerSegment -- Gom theo nhãn phân nhóm.
ORDER BY a.CustomerSegment; -- Sắp nhãn theo collation.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 42 =====
-- Bài 42 — Cohort theo tháng mua đầu tiên
-- ĐỀ BÀI:
-- - Tìm tháng mua đầu tiên từ **toàn bộ lịch sử** đơn đã giao. Chỉ chọn cohort có tháng mua đầu tiên trong năm 2024.
-- - ActivityMonth là ngày đầu tháng có đơn đã giao, chỉ quan sát đến hết **2024-12-31**.
-- - MonthIndex = DATEDIFF theo tháng từ CohortMonth đến ActivityMonth, bắt đầu bằng 0. Mỗi khách đếm một lần mỗi tháng hoạt động.
-- - Tính CohortSize, ActiveCustomers, RetentionRate = ActiveCustomers / CohortSize * 100.
-- - Tạo đủ ô CohortMonth–ActivityMonth từ tháng bắt đầu cohort đến tháng 12/2024. Ô đã quan sát nhưng không mua là 0; không tạo tháng tương lai sau 12/2024.
-- 
-- **Đầu ra:** CohortMonth, ActivityMonth, MonthIndex, CohortSize, ActiveCustomers, RetentionRate. Có thể thêm PIVOT theo MonthIndex. MonthIndex 0 phải đạt 100% mỗi cohort.
;WITH Months AS ( -- Tạo 12 tháng quan sát, không tạo tháng tương lai ngoài năm.
    SELECT DATEADD(month, v.n, CONVERT(date, '20240101')) AS MonthStart -- Sinh các ngày đầu tháng 2024.
    FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11)) AS v(n) -- Dãy 0 đến 11.
), FirstPurchase AS ( -- Tìm lần mua đầu trên toàn bộ lịch sử trước.
    SELECT h.CustomerID, MIN(h.OrderDate) AS FirstPurchaseDate -- Ngày mua sớm nhất của mỗi khách.
    FROM Sales.SalesOrderHeader AS h -- Nguồn toàn bộ đơn, không lọc năm ở bước này.
    WHERE h.Status = 5 -- Chỉ công nhận đơn đã giao.
    GROUP BY h.CustomerID -- Một dòng mốc đầu tiên cho mỗi khách.
), CohortCustomers AS ( -- Chọn đúng khách mới của năm 2024.
    SELECT f.CustomerID, -- Khóa khách thuộc cohort.
        DATEFROMPARTS(YEAR(f.FirstPurchaseDate), MONTH(f.FirstPurchaseDate), 1) AS CohortMonth -- Chuẩn hóa tháng mua đầu.
    FROM FirstPurchase AS f -- Đọc mốc đầu tiên đã tính từ đủ lịch sử.
    WHERE f.FirstPurchaseDate >= '20240101' AND f.FirstPurchaseDate < '20250101' -- Chỉ giữ cohort năm 2024.
), CohortSizes AS ( -- Xác định mẫu số cố định của từng cohort.
    SELECT c.CohortMonth, COUNT(*) AS CohortSize -- Đếm khách mới trong cùng tháng đầu tiên.
    FROM CohortCustomers AS c -- Đầu vào một dòng mỗi khách.
    GROUP BY c.CohortMonth -- Một dòng quy mô mỗi cohort.
), CustomerActivity AS ( -- Chuẩn hóa hoạt động của khách theo tháng, loại nhiều đơn trong cùng tháng.
    SELECT DISTINCT c.CustomerID, c.CohortMonth, -- Giữ mỗi khách trong mỗi tháng hoạt động một lần.
        DATEFROMPARTS(YEAR(h.OrderDate), MONTH(h.OrderDate), 1) AS ActivityMonth -- Tháng khách có mua.
    FROM CohortCustomers AS c -- Chỉ quan sát khách của các cohort đã chọn.
    INNER JOIN Sales.SalesOrderHeader AS h ON h.CustomerID = c.CustomerID -- Tìm các lần mua của khách đó.
    WHERE h.Status = 5 -- Chỉ đơn đã giao tạo hoạt động.
      AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Quan sát tới hết năm 2024.
), ActiveCounts AS ( -- Đếm khách hoạt động trong từng ô của ma trận cohort.
    SELECT a.CohortMonth, a.ActivityMonth, COUNT(*) AS ActiveCustomers -- COUNT đúng vì khách-tháng đã loại trùng.
    FROM CustomerActivity AS a -- Đọc các lần hiện diện khách-tháng.
    GROUP BY a.CohortMonth, a.ActivityMonth -- Tạo một dòng mỗi cặp cohort-tháng hoạt động.
) -- Kết thúc các bước chuẩn bị cohort.
SELECT cs.CohortMonth, m.MonthStart AS ActivityMonth, -- Xuất cặp cohort và tháng quan sát.
    DATEDIFF(month, cs.CohortMonth, m.MonthStart) AS MonthIndex, -- Độ lệch tháng bắt đầu từ 0.
    cs.CohortSize, -- Mẫu số giữ nguyên qua các tháng của cohort.
    COALESCE(ac.ActiveCustomers, 0) AS ActiveCustomers, -- Ô không có người mua được bổ sung 0.
    CAST(100.0 * COALESCE(ac.ActiveCustomers, 0) / NULLIF(cs.CohortSize, 0) AS decimal(10,2)) AS RetentionRate -- Tính tỷ lệ phần trăm an toàn.
FROM CohortSizes AS cs -- Một dòng cho mỗi cohort gốc.
CROSS JOIN Months AS m -- Tạo mọi cặp cohort-tháng để không bỏ các ô 0.
LEFT JOIN ActiveCounts AS ac ON ac.CohortMonth = cs.CohortMonth -- Ghép số hoạt động của đúng cohort.
    AND ac.ActivityMonth = m.MonthStart -- Đồng thời phải là đúng tháng quan sát.
WHERE m.MonthStart >= cs.CohortMonth -- Loại các tháng trước khi cohort hình thành.
ORDER BY cs.CohortMonth, m.MonthStart; -- Sắp thành các chuỗi thời gian theo cohort.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 43 =====
-- Bài 43 — Đối soát tiền bán hàng
-- ĐỀ BÀI:
-- - Trên **toàn bộ lịch sử** đơn đã giao, SUM(LineTotal) theo SalesOrderID thành DetailRevenue.
-- - JOIN header; xuất HeaderRevenue = SubTotal, DetailRevenue và Difference = HeaderRevenue - DetailRevenue, giữ độ chính xác trước khi làm tròn.
-- - Đếm đơn có ABS(Difference) > 0.01, tìm chênh lệch tuyệt đối lớn nhất và tổng Difference.
-- - Kiểm tra TotalDue = SubTotal + TaxAmt + Freight, cũng dùng ngưỡng sai lệch 0.01.
-- - Giải thích vì sao SUM(TotalDue) không bằng SUM(LineTotal), và JOIN header/detail rồi SUM(SubTotal) có thể sai.
-- 
-- **Đầu ra:** bảng một dòng mỗi đơn và bảng tổng hợp lỗi. Header có thể dùng money với 4 chữ số thập phân, còn LineTotal có độ chính xác khác; không yêu cầu bằng nhau tuyệt đối đến mọi chữ số.
DROP TABLE IF EXISTS #OrderReconciliation; -- Cho phép chạy lại riêng bài mà không trùng bảng kết quả tạm.
;WITH DetailRevenue AS ( -- Cộng tiền detail trước khi JOIN header.
    SELECT d.SalesOrderID, CAST(SUM(d.LineTotal) AS decimal(28,6)) AS DetailRevenue -- Giữ đủ 6 số lẻ và chừa độ chính xác cho phép trừ tiếp theo.
    FROM Sales.SalesOrderDetail AS d -- Xét toàn bộ lịch sử chi tiết.
    GROUP BY d.SalesOrderID -- Đảm bảo mỗi mã đơn có một dòng tổng.
) -- Kết thúc tập tổng hợp detail.
SELECT h.SalesOrderID, -- Khóa một dòng đối soát.
    CAST(h.SubTotal AS decimal(19,4)) AS HeaderRevenue, -- Chuyển tiền header sang decimal rõ độ chính xác.
    d.DetailRevenue, -- Giữ nguyên độ chính xác của tổng detail.
    CAST(h.SubTotal AS decimal(19,4)) - d.DetailRevenue AS Difference, -- Chênh lệch tiền hàng header trừ detail.
    CAST(h.TotalDue AS decimal(19,4)) -- Bắt đầu tính sai lệch tổng phải trả.
        - (CAST(h.SubTotal AS decimal(19,4)) + CAST(h.TaxAmt AS decimal(19,4)) + CAST(h.Freight AS decimal(19,4))) AS TotalDueDifference -- So với tiền hàng + thuế + vận chuyển.
INTO #OrderReconciliation -- Lưu kết quả tạm để truy vấn nhiều lần.
FROM Sales.SalesOrderHeader AS h -- Mỗi dòng là một đơn hàng cần đối soát.
LEFT JOIN DetailRevenue AS d ON d.SalesOrderID = h.SalesOrderID -- Giữ cả header chưa có detail để phát hiện thiếu.
WHERE h.Status = 5; -- Đối soát toàn bộ lịch sử đơn đã giao.

SELECT r.SalesOrderID, r.HeaderRevenue, r.DetailRevenue, r.Difference, r.TotalDueDifference -- Hiển thị đầy đủ độ chính xác, không làm tròn.
FROM #OrderReconciliation AS r -- Đọc bảng đối soát từng đơn.
ORDER BY r.SalesOrderID; -- Sắp theo mã đơn.

SELECT COUNT(*) AS OrderCount, -- Đếm tổng đơn đã đối soát.
    SUM(CASE WHEN r.DetailRevenue IS NULL THEN 1 ELSE 0 END) AS MissingDetailOrders, -- Đếm riêng đơn thiếu detail.
    SUM(CASE WHEN ABS(r.Difference) > 0.01 THEN 1 ELSE 0 END) AS RevenueMismatchOrders, -- Đếm sai lệch tiền hàng vượt ngưỡng.
    MAX(ABS(r.Difference)) AS MaxAbsoluteDifference, -- Tìm độ lớn sai lệch lớn nhất.
    SUM(r.Difference) AS TotalDifference, -- Cộng sai lệch có dấu, có thể có bù trừ.
    SUM(CASE WHEN ABS(r.TotalDueDifference) > 0.01 THEN 1 ELSE 0 END) AS TotalDueMismatchOrders -- Kiểm tra riêng phương trình tổng phải trả.
FROM #OrderReconciliation AS r; -- Tổng hợp toàn bộ kết quả đối soát.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 44 =====
-- Bài 44 — CREATE, INSERT SELECT và ALTER
-- ĐỀ BÀI:
-- Tạo `#ProductPractice`: ProductID INT PRIMARY KEY; ProductName NVARCHAR(50) NOT NULL; ListPrice DECIMAL(19,4) NOT NULL CHECK (ListPrice >= 0); Color NVARCHAR(15) NULL. INSERT đúng 20 sản phẩm đầu từ Production.Product theo ProductID tăng dần, ánh xạ Name → ProductName, chỉ rõ danh sách cột. ALTER thêm Note NVARCHAR(100) NULL. Kiểm tra đủ 20 dòng và kiểu dữ liệu phù hợp.
DROP TABLE IF EXISTS #ProductPractice; -- Xóa riêng bảng tạm cùng tên trong phiên để chạy lại bài.
CREATE TABLE #ProductPractice ( -- Tạo bảng tạm, không tạo bảng trong dữ liệu nguồn.
    ProductID int NOT NULL PRIMARY KEY, -- Mã sản phẩm bắt buộc và duy nhất.
    ProductName nvarchar(50) NOT NULL, -- Tên Unicode, không cho phép NULL.
    ListPrice decimal(19,4) NOT NULL CHECK (ListPrice >= 0), -- Giá chính xác 4 số thập phân và không âm.
    Color nvarchar(15) NULL -- Cho phép thiếu thông tin màu.
); -- Kết thúc khai báo cấu trúc.
INSERT INTO #ProductPractice (ProductID, ProductName, ListPrice, Color) -- Chỉ rõ cột đích theo thứ tự cần đưa vào.
SELECT TOP (20) p.ProductID, p.Name, p.ListPrice, p.Color -- Ánh xạ Name của nguồn sang ProductName đích.
FROM Production.Product AS p -- Sao chép dữ liệu thật từ AdventureWorks2025.
ORDER BY p.ProductID; -- Xác định đúng 20 mã nhỏ nhất.
ALTER TABLE #ProductPractice ADD Note nvarchar(100) NULL; -- Thêm cột ghi chú, các dòng đang có nhận NULL.
GO -- Tách batch để các câu sau biên dịch sau khi cột Note đã được thêm.
SELECT pp.ProductID, pp.ProductName, pp.ListPrice, pp.Color, pp.Note -- Kiểm tra cấu trúc và dữ liệu sau ALTER.
FROM #ProductPractice AS pp -- Bảng tạm vẫn tồn tại vì GO không đổi phiên kết nối.
ORDER BY pp.ProductID; -- Sắp mã để nhìn đúng tập 20 sản phẩm.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.

-- ===== BAI 45 =====
-- Bài 45 — UPDATE, DELETE và ROLLBACK
-- ĐỀ BÀI:
-- Từ bảng tạm bài 44, lưu lại dữ liệu trước thay đổi. BEGIN TRANSACTION; chọn đúng 5 ProductID nhỏ nhất vào tập ID cố định; UPDATE Note = N'Đang thực hành' cho tập đó; DELETE đúng các ID đó; kiểm tra còn 15 dòng bên trong transaction. ROLLBACK; kiểm tra trở lại 20 dòng và Note trở lại giá trị cũ. Giải thích khi nào có thể rollback UPDATE/DELETE và tác dụng của COMMIT.
IF OBJECT_ID('tempdb..#ProductPractice') IS NULL -- Kiểm tra bảng tạm bài 44 có tồn tại trong phiên không.
    THROW 50001, N'Hãy chạy bài 44 trong cùng cửa sổ trước.', 1; -- Dừng bài nếu chưa chuẩn bị dữ liệu.
DROP TABLE IF EXISTS #ProductBefore; -- Xóa bản sao tạm của lần thực hành trước.
DROP TABLE IF EXISTS #TargetProducts; -- Xóa tập ID tạm của lần thực hành trước.
SELECT pp.ProductID, pp.ProductName, pp.ListPrice, pp.Color, pp.Note -- Chọn toàn bộ dữ liệu trước thay đổi.
INTO #ProductBefore -- Lưu bản sao trước khi bắt đầu transaction cần rollback.
FROM #ProductPractice AS pp; -- Nguồn là bảng tạm bài 44.
SELECT TOP (5) pp.ProductID -- Chọn đúng 5 mã nhỏ nhất trước mọi thay đổi.
INTO #TargetProducts -- Lưu cố định mã cần cập nhật và xóa.
FROM #ProductPractice AS pp -- Đọc tập 20 sản phẩm thực hành.
ORDER BY pp.ProductID; -- Quy định rõ 5 sản phẩm nào là mục tiêu.

BEGIN TRY -- Bắt đầu khối có xử lý lỗi.
    BEGIN TRANSACTION; -- Mở transaction bao trùm UPDATE và DELETE tiếp theo.
    UPDATE pp -- Chỉ cập nhật bảng tạm có alias pp.
    SET pp.Note = N'Đang thực hành' -- Đổi nội dung ghi chú của các dòng mục tiêu.
    FROM #ProductPractice AS pp -- Xác định bảng cần thay đổi.
    INNER JOIN #TargetProducts AS t ON t.ProductID = pp.ProductID; -- Chỉ cập nhật 5 ID đã chọn cố định.
    SELECT @@ROWCOUNT AS UpdatedRows; -- Lấy số dòng UPDATE vừa tác động, phải đọc ngay sau UPDATE.
    SELECT pp.ProductID, pp.Note -- Xem ghi chú đã thay đổi bên trong transaction.
    FROM #ProductPractice AS pp -- Đọc bảng đang có thay đổi chưa commit.
    INNER JOIN #TargetProducts AS t ON t.ProductID = pp.ProductID -- Chỉ xem 5 dòng mục tiêu.
    ORDER BY pp.ProductID; -- Sắp mã để kiểm tra.
    DELETE pp -- Xóa các dòng của bảng tạm, không phải bảng nguồn.
    FROM #ProductPractice AS pp -- Xác định bảng bị xóa dòng.
    INNER JOIN #TargetProducts AS t ON t.ProductID = pp.ProductID; -- Xóa đúng tập 5 ID vừa cập nhật.
    SELECT @@ROWCOUNT AS DeletedRows; -- Số dòng DELETE vừa tác động, dự kiến là 5.
    SELECT COUNT(*) AS RowsInsideTransaction FROM #ProductPractice; -- Bên trong transaction còn 15 dòng.
    ROLLBACK TRANSACTION; -- Hủy cả UPDATE và DELETE trong transaction này.
END TRY -- Kết thúc nhánh chạy thành công.
BEGIN CATCH -- Xử lý nếu một câu trong TRY phát sinh lỗi lúc chạy.
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION; -- Hủy transaction còn mở để không để sót thay đổi hoặc khóa.
    THROW; -- Báo lại lỗi gốc để người học biết bước nào thất bại.
END CATCH; -- Kết thúc xử lý lỗi.

SELECT COUNT(*) AS RowsAfterRollback FROM #ProductPractice; -- Sau rollback phải khôi phục 20 dòng.
SELECT pp.ProductID, pp.ProductName, pp.ListPrice, pp.Color, pp.Note -- Xem cả giá trị Note đã trở về trước thay đổi.
FROM #ProductPractice AS pp -- Đọc lại bảng tạm sau khôi phục.
ORDER BY pp.ProductID; -- Sắp như bản sao ban đầu để đối chiếu bằng mắt.

SELECT ProductID, ProductName, ListPrice, Color, Note FROM #ProductPractice -- Tìm dòng hiện tại mà bản sao cũ không có.
EXCEPT -- So sánh tập, bao gồm việc xử lý NULL trong so sánh tập.
SELECT ProductID, ProductName, ListPrice, Color, Note FROM #ProductBefore; -- Không có dòng khác thì kết quả rỗng.

SELECT ProductID, ProductName, ListPrice, Color, Note FROM #ProductBefore -- Tìm dòng ban đầu bị thiếu hoặc bị thay đổi.
EXCEPT -- Kiểm tra thêm chiều ngược lại để phát hiện mọi khác biệt tập.
SELECT ProductID, ProductName, ListPrice, Color, Note FROM #ProductPractice; -- Kết quả cũng phải rỗng sau rollback đúng.
GO -- Kết thúc batch của bài; vẫn giữ phiên và các bảng tạm.
