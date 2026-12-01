-- ============================================================================================ --
-- TEST FINAL SQL - LÊ TẤN VĨ
-- CASE STUDY 1 & CASE STUDY 2 (AdventureWorks2025)
-- ============================================================================================ --

-- CASE STUDY 1 --
-- ============================================================================================ -- 
-- Q1: Doanh  Thu theo vùng (SubTotal trong SalesOrderHeader) --
SELECT 
	ST.TerritoryID,
	ST.Name AS TerritoryName,
	SUM(SOH.SubTotal) AS TongDoanhThu
FROM Sales.SalesTerritory ST 
INNER JOIN Sales.SalesOrderHeader SOH ON SOH.TerritoryID = ST.TerritoryID
WHERE SOH.OrderDate >= '20130101' AND SOH.OrderDate < '20240101'
GROUP BY ST.TerritoryID, ST.Name


-- Q2.1: Doanh thu theo sản phẩm (LineTotal Trong SalesOrderDetail) --
SELECT TOP(5)
	P.ProductID,
	P.Name AS ProductName,
	SUM(SOD.LineTotal) AS DoanhThu
FROM Production.Product P
INNER JOIN Sales.SalesOrderDetail SOD ON SOD.ProductID = P.ProductID
INNER JOIN Sales.SalesOrderHeader SOH ON SOH.SalesOrderID = SOD.SalesOrderID
WHERE SOH.OrderDate >= '20130101' AND SOH.OrderDate < '20140101'
GROUP BY P.ProductID, P.Name
ORDER BY SUM(SOD.LineTotal) DESC;


-- ============================================================================================ -- 
-- Q2.2 --
-- CTE1: Tính doanh thu của từng ngành hàng phụ(LineTotal Trong SalesOrderDetail)
WITH DoanhThuNganhHangPhu AS(
	SELECT 
		PS.ProductSubcategoryID,
		PS.Name AS ProductSubCategoryName,
		SUM(SOD.LineTotal) AS DThuNganhHangPhu
	FROM Production.Product P
	INNER JOIN Sales.SalesOrderDetail SOD ON SOD.ProductID = P.ProductID
	INNER JOIN Production.ProductSubcategory PS ON PS.ProductSubcategoryID = P.ProductSubcategoryID
	GROUP BY PS.ProductSubcategoryID,
			PS.Name
),
-- CTE2: Tính Tỷ lệ doanh thu của từng ngành hàng phụ bằng cách: 
-- Tổng doanh thu của từng ngành hàng phụ * 100 / Tổng doanh thu cảu toàn bộ các ngành hàng
TyLeDoanhThuNganhHangPhu AS(
	SELECT
		ProductSubcategoryID,
		ProductSubCategoryName,
		DThuNganhHangPhu,
		 -- Sử dụng NULLIF để tránh chia lỗi cho 0 & OVER(): Là lẫy mẫu chung cho toàn bộ ngành hàng | Khi chia là sẽ lấy từng doanh thu của ngành hàng phụ chia cho cái mẫu chung ấy
		DThuNganhHangPhu * 100 / NULLIF(SUM(DThuNganhHangPhu) OVER(), 0) AS TLeDThuNganhHangPhu
	FROM DoanhThuNganhHangPhu
),
-- CTE3: cộng dồn lại tỷ lệ theo thứ tự cao đến thấp
CongDonTyLe AS(
	SELECT
		ProductSubcategoryID,
		ProductSubCategoryName,
		DThuNganhHangPhu,
		TLeDThuNganhHangPhu,
		SUM(TLeDThuNganhHangPhu) OVER(
									ORDER BY DThuNganhHangPhu DESC, ProductSubCategoryID
									ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW -- cộng từ dòng đầu tiên đến dòng hiện tại.
								) AS CongDonTyLeTheoThuTu
	FROM TyLeDoanhThuNganhHangPhu
)

SELECT 
	ProductSubcategoryID,
	ProductSubCategoryName,
	DThuNganhHangPhu,
	TLeDThuNganhHangPhu,
	CongDonTyLeTheoThuTu
FROM CongDonTyLe
WHERE CongDonTyLeTheoThuTu - TLeDThuNganhHangPhu < 70;


-- ============================================================================================ -- 
-- Q3: Xác định khách hàng có tổng chi tiêu cao nhất trong từng tháng của năm 2013. --
-- Sử dụng (TotalDue - trong SalesOrderHeader) để tính tổng tiền khách hàng phải trả trong tháng --
WITH DTTheoThangCuaNam AS(
SELECT
	DATEFROMPARTS(Year(SOH.OrderDate), MONTH(SOH.OrderDate), 1) AS MonthStart, -- Tạo khóa tháng-năm để gom đơn theo từng tháng
	SOH.CustomerID,
	SUM(SOH.TotalDue) AS TongTien
FROM Sales.SalesOrderHeader SOH
WHERE SOH.OrderDate >= '20130101' AND SOH.OrderDate < '20140101'
GROUP BY DATEFROMPARTS(Year(SOH.OrderDate), MONTH(SOH.OrderDate), 1),
		SOH.CustomerID
),
PhanCapTheoThangCuaNam AS(
	SELECT
		MonthStart,
		CustomerID,
		TongTien,
		RANK() OVER (
			PARTITION BY MonthStart
			ORDER BY TongTien DESC
		) AS PhanCap
	FROM DTTheoThangCuaNam
)
SELECT 
	MonthStart,
	CustomerID,
	TongTien,
	PhanCap
FROM PhanCapTheoThangCuaNam
WHERE PhanCap = 1


-- ============================================================================================ -- 
-- Q4. Tìm tháng có doanh thu cao nhất và thấp nhất trong năm 2013 --
-- Sử dụng SubTotal để tìm doanh thu theo yêu cầu --
WITH DoanhThuTheoThang AS(
	SELECT
		DATEFROMPARTS(Year(SOH.OrderDate), Month(SOH.OrderDate), 1) AS MonthStart,
		SUM(SOH.Subtotal) AS TongDoanhThu
	FROM Sales.SalesOrderHeader SOH
	WHERE SOH.OrderDate >= '20130101' AND SOH.OrderDate < '20140101' AND SOH.Status = 5
	GROUP BY DATEFROMPARTS(Year(SOH.OrderDate), Month(SOH.OrderDate), 1)
),
PhanCapTheoThang AS(
	SELECT
		MonthStart,
		TongDoanhThu,
		DENSE_RANK() OVER(ORDER BY TongDoanhThu Desc) AS DoanhThuCaoNhat, -- Xếp doanh thu giảm dần; hạng 1 là tháng cao nhất.
		DENSE_RANK() OVER(ORDER BY TongDoanhThu Asc) AS DoanhThuThapNhat -- Xếp doanh thu tăng dần; hạng 1 là tháng thấp nhất.
	FROM DoanhThuTheoThang
)
SELECT
	MonthStart,
	CASE
		WHEN DoanhThuCaoNhat = 1 AND DoanhThuThapNhat = 1 THEN N'Cao nhất và thấp nhất'
		WHEN DoanhThuCaoNhat = 1 THEN N'Cao nhất'
		ELSE N'Thấp nhất'
	END AS DoanhThuTheoDieuKien
FROM PhanCapTheoThang
WHERE DoanhThuCaoNhat = 1 -- Lấy tháng hoặc các tháng đồng hạng cao nhất.
   OR DoanhThuThapNhat = 1; -- Đồng thời lấy tháng hoặc các tháng đồng hạng thấp nhất.


-- ============================================================================================ -- 
-- Q5. Tính tỷ trọng doanh thu mỗi nhân viên bán hàng (SalesPerson) đóng góp trong năm 2013, và xếp hạng nhân viên theo doanh thu (cao → thấp).--
WITH DoanhThuTheoNhanVien AS(
	SELECT
		SOH.SalesPersonID,
		SUM(SOH.SubTotal) AS TongDoanhThu
	FROM Sales.SalesOrderHeader SOH
	WHERE SOH.OrderDate >= '20130101' AND SOH.OrderDate < '20140101'
		 AND SOH.SalesPersonID IS NOT NULL
	GROUP BY SOH.SalesPersonID
),
XepHangNhanVien AS(
	SELECT 
		DT.SalesPersonID,
		CONCAT(P.FirstName, ' ' , P.LastName) AS SalesPersonName,
		DT.TongDoanhThu,
		100 * DT.TongDoanhThu / NULLIF(SUM(DT.TongDoanhThu) OVER(), 0) AS TyTrongDoanhThu,
		DENSE_RANK() OVER (ORDER BY DT.TongDoanhThu DESC) AS XepHangDoanhThu -- Xếp hạng doanh thu giảm dần; doanh thu bằng nhau thì đồng hạng
	FROM DoanhThuTheoNhanVien DT
	INNER JOIN Sales.SalesPerson SP ON SP.BusinessEntityID = SalesPersonID
	INNER JOIN Person.Person P ON P.BusinessEntityID = DT.SalesPersonID
)

SELECT 
	SalesPersonID,
	SalesPersonName,
	TongDoanhThu,
	TyTrongDoanhThu,
	XepHangDoanhThu
FROM XepHangNhanVien;

-- =============================================== CASE STUDY 2 — Phân tích hiệu quả nhân sự (3.5đ) ========================================== --
-- Q1. Tính tổng số nhân viên hiện tại trong từng phòng ban; xác định phòng ban có ít nhân viên nhất.
-- SỬ DỤNG LEFT JOIN ĐỂ HIỂN THI PHẦN GHI CHÚ danh sách của phòng ban không ít nhân viên nhất(THEO DẠNG NULL)
WITH TongNhanVienTrongPB AS(
SELECT
	D.DepartmentID,
	D.Name AS DepartmentName,
	COUNT(E.BusinessEntityID) AS TongSoNhanVien
FROM HumanResources.Employee E 
LEFT JOIN HumanResources.EmployeeDepartmentHistory EPH ON EPH.BusinessEntityID = E.BusinessEntityID
LEFT JOIN HumanResources.Department D ON D.DepartmentID = EPH.DepartmentID
WHERE E.CurrentFlag = 1 -- Chỉ tính nhân viên hiện tại.
GROUP BY D.DepartmentID,
	D.Name 
),
PhongBanItNhanVienNhat AS(
SELECT T.DepartmentID,
	T.DepartmentName,
	T.TongSoNhanVien
FROM TongNhanVienTrongPB T
WHERE T.TongSoNhanVien = (SELECT MIN(T1.TongSoNhanVien)
						  FROM TongNhanVienTrongPB T1
						  )
)
SELECT 
	T.DepartmentID,
	T.DepartmentName,
	T.TongSoNhanVien,
	CASE 
		WHEN I.DepartmentID IS NOT NULL THEN N'Ít nhân viên nhất'
	END AS GhiChu
FROM TongNhanVienTrongPB T
LEFT JOIN PhongBanItNhanVienNhat I ON I.DepartmentID = T.DepartmentID
ORDER BY
    T.TongSoNhanVien ASC, -- Xếp phòng ban ít nhân viên lên trước.
    T.DepartmentID; -- Nếu bằng số nhân viên thì xếp theo mã phòng ban.


-- ============================================================================================ -- 
-- Q2. (giả định thâm niên tính tới năm 2015) 
-- Liệt kê 5 nhân viên có thâm niên cao nhất trong từng phòng ban(CÓ SÀI WINDOW FUNCTION), gồm: Tên, Chức danh, Phòng ban, Thâm niên (năm). 
WITH NhanVienPhongBan2015 AS(
SELECT 
	E.BusinessEntityID AS EmployeeID,
	CONCAT(P.FirstName,' ', P.LastName) AS EmployeeName,
	E.JobTitle, -- Chức danh
	D.DepartmentID,
	D.Name AS DepartmentName,
	E.HireDate, -- Ngày vào làm
	DATEDIFF(YEAR, E.HireDate,'20151231') AS SoThamNienCuaNhanVien
FROM HumanResources.Employee E 
INNER JOIN HumanResources.EmployeeDepartmentHistory EPH ON EPH.BusinessEntityID = E.BusinessEntityID 
											AND EPH.StartDate <= '20151231' AND (EPH.EndDate IS NULL OR EPH.EndDate >= '20151231') -- Chua nghi lam or ngay ketthuc > ngaybatdau
INNER JOIN HumanResources.Department D ON D.DepartmentID = EPH.DepartmentID 
INNER JOIN Person.Person P ON P.BusinessEntityID = E.BusinessEntityID
WHERE E.HireDate <= '20151231'
),
XepHangNhanVien AS( -- Xếp hạng nhân nhan viên riêng trong từng phòng ban
	SELECT
        EmployeeID,
        EmployeeName,
        JobTitle,
        DepartmentID,
        DepartmentName,
        HireDate,
        SoThamNienCuaNhanVien,
		ROW_NUMBER() OVER( -- Sử dụng để đánh số thứ tự từng dòng theo cách sắp xếp chỉ định.
			PARTITION BY DepartmentID -- Đánh số từ đầu cho mỗi phòng ban.
			ORDER BY SoThamNienCuaNhanVien DESC, HireDate ASC, EmployeeID ASC -- Thâm niên cao trước; nếu bằng nhau, ngày vào làm sớm hơn được xếp trước.
			) AS ThuTu
	FROM NhanVienPhongBan2015
)

SELECT
    EmployeeID,
    EmployeeName,
    JobTitle,
    DepartmentName,
    SoThamNienCuaNhanVien
FROM XepHangNhanVien
WHERE ThuTu <= 5 -- Lấy tối đa 5 nhân viên đầu tiên trong mỗi phòng ban.
ORDER BY DepartmentName, ThuTu;


-- ============================================================================================ -- 
-- Q3. Tìm chức danh có nhiều nhân viên nhất và ít nhất. --
-- CTE1: Đếm nhân viên theo chức danh
WITH NhanVienChucDanh AS(
	SELECT
		E.JobTitle,
		COUNT(*) AS EmployeeCount
	FROM HumanResources.Employee E
	GROUP BY E.JobTitle
),
-- CTE2: Thứ hạng nhiều và ít nhất
ThuHangNhanVien AS (
	SELECT
		JobTitle,
		EmployeeCount,
		DENSE_RANK() OVER (ORDER BY EmployeeCount DESC) AS ChucDanhNhieuNhanVienNhat, -- Hạng 1 là chức danh có nhiều nhân viên nhất.
		DENSE_RANK() OVER (ORDER BY EmployeeCount ASC) AS ChucDanhItNhanVienNhat -- Hạng 1 là chức danh có ít nhân viên nhất.
	FROM NhanVienChucDanh
)
SELECT 
	JobTitle,
	EmployeeCount,
	CASE 
		WHEN ChucDanhNhieuNhanVienNhat = 1 AND ChucDanhItNhanVienNhat =1 THEN N'Nhiều nhất và ít nhất'
		WHEN ChucDanhNhieuNhanVienNhat = 1 THEN N'Nhiều nhân viên nhất'
		ELSE N'Ít nhân viên nhất'
	END AS PhanLoai
FROM ThuHangNhanVien
WHERE ChucDanhNhieuNhanVienNhat = 1
	OR ChucDanhItNhanVienNhat = 1
