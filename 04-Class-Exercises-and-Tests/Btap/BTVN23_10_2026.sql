/*
Bài 1: Phân khúc giá sản phẩm theo dòng sản phẩm
Bảng: Production.Product
Chỉ xét sản phẩm có ListPrice > 0 và StandardCost > 0. Phân loại mỗi sản phẩm vào nhóm giá:
Thấp: ListPrice < 100
Trung bình: từ 100 đến 1000
Cao: > 1000

Với mỗi cặp (ProductLine, nhóm giá), hiển thị:
Số sản phẩm
Biên lợi nhuận trung bình (ListPrice - StandardCost) / ListPrice (dạng %)
Giá cao nhất
Chỉ giữ các nhóm có ít nhất 5 sản phẩm và biên lợi nhuận trung bình > 30%. Sản phẩm có Pro	ductLine NULL hiển thị là 'Khác'.
---	
*/

with phanKhuc AS(
	select ISNULL(ProductLine, N'Khác') AS ProductLine, ListPrice, StandardCost, 
	case
		when ListPrice > 0 and ListPrice < 100 THEN N'Thấp'
		when ListPrice >= 100 and ListPrice <= 1000 THEN N'Trung bình'
		else N'Cao'
	end as nhomGia	
	from Production.Product
	where ListPrice > 0 and StandardCost > 0
)	

select ProductLine, nhomGia, COUNT(*) AS soSanPham, ROUND(AVG((ListPrice - StandardCost) * 100 / ListPrice), 2) as BienLoiNhuanTbinh,
		MAX(ListPrice) as GiaCaoNhat
from phanKhuc
GROUP BY ProductLine, nhomGia
HAVING COUNT(*) >= 5 AND AVG((ListPrice - StandardCost)*100 / ListPrice) > 30

/*
Bài 2: So sánh kênh bán Online và Sales Rep theo năm
Bảng: Sales.SalesOrderHeader
Với mỗi năm đặt hàng(Sử dụng Group by theo năm), hiển thị:
	- Tổng số đơn
	- Số đơn online (OnlineOrderFlag = 1) và số đơn do sales rep(OnlineOrderFlag = 0)
	- Tỷ lệ đơn online (%)
	- Tổng TotalDue của các đơn đã giao (Status = 5), tính riêng cho từng kênh (2 cột)
	- Tỷ lệ Freight / SubTotal trung bình của toàn bộ đơn trong năm 
(NULLIF: so sánh hai biểu thức và trả về giá trị NULL nếu chúng bằng nhau; nếu không bằng nhau, nó trả về biểu thức đầu tiên.)
Chỉ hiển thị các năm có tỷ lệ đơn online > 50% hoặc tổng doanh thu đơn đã giao > 5,000,000.

*/ 

with kenhBanOnline as(
	select YEAR(OrderDate) AS Nam, count(*) as tongSoDon,
	SUM(CASE WHEN OnlineOrderFlag = 1 THEN 1 ELSE 0 END) AS SoDonOnline,
	SUM(CASE WHEN OnlineOrderFlag = 0 THEN 1 ELSE 0 END) AS SoDonSalesRep,
	SUM(CASE WHEN OnlineOrderFlag = 1 AND STATUS = 5 THEN TOTALDUE ELSE 0 END) AS DoanhThuOnline,
	SUM(CASE WHEN OnlineOrderFlag = 0 AND STATUS = 5 THEN TOTALDUE ELSE 0 END) AS DoanhThuSalesRep,
	AVG(Freight * 100 / NULLIF(SubTotal, 0)) AS TyLeFreightTB 
	from Sales.SalesOrderHeader
	GROUP BY YEAR(OrderDate)
)

select Nam, tongSoDon,SoDonOnline, SoDonSalesRep,ROUND(SoDonOnline * 100 / tongSoDon,2) AS TyLeOnline,DoanhThuOnline, DoanhThuSalesRep,
		Round(TyLeFreightTB,2) as TyLeFreightTB
from kenhBanOnline
where soDonOnline * 100.0 / tongSoDon > 50
   OR doanhThuOnline + doanhThuSalesRep > 5000000;
/*
Bài 3: Phân tích chiết khấu theo sản phẩm
Bảng: Sales.SalesOrderDetail
Với mỗi ProductID, tính:
	- Tổng số lượng bán
	- Số lượng bán có chiết khấu (UnitPriceDiscount > 0)
	- Tỷ lệ số lượng có chiết khấu (%) -- Dung trong Select, khong khai bao trong bang tmp
	- Doanh thu gộp SUM(OrderQty * UnitPrice) và doanh thu thực SUM(LineTotal)
	- Tiền chiết khấu đã "mất" = doanh thu gộp - doanh thu thực
Chỉ giữ sản phẩm có tổng số lượng > 200 và tỷ lệ chiết khấu > 0. Sắp xếp theo tiền chiết khấu giảm dần, lấy top 10.

*/
select * from Sales.SalesOrderDetail;

with ptichck as(
select ProductID, SUM(OrderQty) AS tongSoLuongBan, 
	SUM(CASE WHEN UnitPriceDiscount > 0 THEN OrderQty ELSE 0 END) AS soLuongBanCoChietKhau,
	SUM(OrderQty * UnitPrice) AS doanhThuGop,
	SUM(LineTotal) AS doanhThuThuc
from Sales.SalesOrderDetail
GROUP BY ProductID
)

select TOP 10 ProductID, tongSoLuongBan, soLuongBanCoChietKhau,
	ROUND(soLuongBanCoChietKhau * 100/tongSoLuongBan, 2) as tyLeSoLuongCoCK,
	doanhThuGop,
	doanhThuThuc,
	doanhThuGop - doanhThuThuc as tienCKDaMat
from ptichck
where tongSoLuongBan > 200 AND soLuongBanCoChietKhau > 0
order by tienCKDaMat desc
/*
Bài 4: Thống kê nhân sự theo chức danh
Bảng: HumanResources.Employee
Chỉ xét nhân viên đang làm việc (CurrentFlag = 1). Với mỗi JobTitle, hiển thị:
	- Số nhân viên, trong đó số nam (Gender = 'M') và số nữ
	- Số nhân viên đã kết hôn (MaritalStatus = 'M')
	- Số giờ nghỉ phép (VacationHours) trung bình
	- Chênh lệch giữa SickLeaveHours lớn nhất và nhỏ nhất
	- Năm vào làm sớm nhất (YEAR(HireDate))
Chỉ giữ các chức danh có ít nhất 2 nhân viên, nghỉ phép trung bình > 40 giờ và chênh lệch giờ nghỉ ốm > 10.

*/
select * from HumanResources.Employee

select JobTitle, Count(*) AS tongNhanVien,
	SUM(CASE WHEN Gender = 'M' THEN 1 ELSE 0 END) AS soNam,
	SUM(CASE WHEN Gender = 'F' THEN 1 ELSE 0 END) AS soNu,
	SUM(CASE WHEN MaritalStatus = 'M' THEN 1 ELSE 0 END) AS soNvKetHon,
	ROUND(AVG(VacationHours),2) AS soGioNghiPhepTBinh,
	MAX(SickLeaveHours) - Min(SickLeaveHours) AS chenhLechSickLeaveHours,
	Min(Year(HireDate)) AS namVaoLamSomNhat
from HumanResources.Employee
where CurrentFlag = 1
GROUP BY JobTitle
HAVING COUNT(*) >= 2
	AND AVG(VacationHours) > 40
	AND MAX(SickLeaveHours) - Min(SickLeaveHours) > 10;
	
/*
Bài 5: Phân khúc khách hàng bằng CTE hai bước
Bảng: Sales.SalesOrderHeader
	- Bước 1 (CTE): với mỗi CustomerID, tính tổng số đơn, tổng TotalDue, giá trị đơn trung bình, ngày đặt đầu tiên và ngày đặt gần nhất (MIN/MAX của OrderDate).
	- Bước 2 (truy vấn ngoài): phân khách hàng thành nhóm bằng CASE:
		+ VIP: tổng chi tiêu ≥ 100,000
		+ Thân thiết: từ 10,000 đến dưới 100,000
		+ Thường: dưới 10,000

Với mỗi nhóm, hiển thị số khách hàng, số khách mua từ 2 đơn trở lên, tổng doanh thu, số đơn trung bình mỗi khách và giá trị đơn trung bình.
Chỉ hiển thị nhóm có hơn 10 khách hàng.
select * from Sales.SalesOrderHeader
*/

with thongKeKhachHang AS(
	select CustomerID, Count(*) as tongSoDon,
		SUM(TotalDue) as TongChiTieu,
		AVG(TotalDue) as GiaTriDonTB,
		MIN(OrderDate) AS NgayDatDauTien,
		MAX(OrderDate) AS NgayDatGanNhat
	from Sales.SalesOrderHeader
	group by CustomerID
)

select
	CASE 
		WHEN TongChiTieu >= 100000 THEN N'VIP' 
		WHEN TongChiTieu >= 10000 THEN N'Thân thiết'
		ELSE N'Thường'
		END AS NhomKhachHang,
	COUNT(*) AS soKhachHang,
	SUM(CASE WHEN tongSoDon >= 2 THEN 1 ELSE 0 END) AS SoKhachTu2Don,
	SUM(TongChiTieu) AS TongDoanhThu,
	ROUND(AVG(TongSoDon), 2) AS SoDonTBMoiKhach, 
	ROUND(SUM(TongChiTieu) / SUM(TongSoDon), 2) AS GiaTriDonTB
from thongKeKhachHang
GROUP BY
    CASE
        WHEN TongChiTieu >= 100000 THEN N'VIP'
        WHEN TongChiTieu >= 10000 THEN N'Thân thiết'
        ELSE N'Thường'
    END
HAVING COUNT(*) > 10;


-- ====================================================================================================================================================--
-- BÀI TẬP JOIN (27/10/2026)

/*
Bài tập 1: Tính tổng số lượng sản phẩm đã được bán (INNER JOIN)
Yêu cầu: Liệt kê tất cả các sản phẩm (Product) và tổng số lượng (Total Quantity) của từng sản phẩm đã bán, chỉ bao gồm các sản phẩm có tổng số lượng lớn hơn 50.
Gợi ý:
	- Dữ liệu về sản phẩm nằm trong bảng Production.Product.
	- Thông tin về chi tiết đơn hàng nằm trong bảng Sales.SalesOrderDetail.
	- Liên kết hai bảng thông qua cột ProductID.
*/

select p.ProductID, p.Name, COUNT(*) AS TotalQuantity
from Production.Product p
inner join Sales.SalesOrderDetail Sod ON p.productID = Sod.productID
group by p.ProductID, p.Name
HAVING COUNT(*) > 50;

/*
Bài tập 2: Tìm danh sách các khách hàng không có đơn hàng nào (LEFT JOIN)
Yêu cầu: Liệt kê tất cả các khách hàng (CustomerID, FirstName, LastName(ko có FirstName và LastName)) và kiểm tra khách hàng nào chưa có đơn hàng.
Gợi ý:
	-Dữ liệu khách hàng nằm trong bảng Sales.Customer.
	-Thông tin về đơn hàng nằm trong bảng Sales.SalesOrderHeader.
	-Sử dụng LEFT JOIN và lọc các khách hàng không có đơn hàng.
*/

select Cus.CustomerID, P.FirstName, P.LastName
from Sales.Customer Cus
LEFT JOIN Person.Person P ON P.BusinessEntityID = Cus.PersonID
LEFT JOIN Sales.SalesOrderHeader SOH ON SOH.CustomerID = Cus.CustomerID
WHERE SOH.SalesOrderID IS NULL
/*
Bài tập 3: Tính tổng doanh thu theo vùng (FULL JOIN)
Yêu cầu: Tính tổng doanh thu (LineTotal) của các đơn hàng theo từng vùng (TerritoryID) và chỉ hiển thị các vùng có tổng doanh thu lớn hơn 100,000.
Gợi ý:
Dữ liệu vùng nằm trong bảng Sales.SalesTerritory.
Thông tin về đơn hàng nằm trong bảng Sales.SalesOrderHeader.
FULL JOIN được dùng để đảm bảo hiển thị cả vùng có hoặc không có đơn hàng.
*/

select ST.TerritoryID, ROUND(SUM(SOD.LineTotal),2) as TongDoanhThu
from Sales.SalesTerritory ST 
Full join Sales.SalesOrderHeader SOH ON SOH.TerritoryID = ST.TerritoryID
Full Join Sales.SalesOrderDetail SOD ON SOD.SalesOrderID = SOH.SalesOrderID
Group by ST.TerritoryID
HAVING SUM(SOD.LineTotal) > 100000

/*
Bài tập 4: Tìm khách hàng và tổng số lượng đơn hàng của họ (INNER JOIN + GROUP BY)
--> Yêu cầu: Liệt kê CustomerID và tổng số lượng đơn hàng của từng khách hàng, chỉ hiển thị các khách hàng có từ 5 đơn hàng trở lên.
*/
select cus.CustomerID, COUNT(*) AS tongSoLuongDon
from Sales.Customer cus
inner join [Sales].[SalesOrderHeader] SOH ON SOH.CustomerID = cus.CustomerID
Group by cus.CustomerID
HAVING COUNT(*) >= 5

/*
Bài tập 5: Tìm các sản phẩm có doanh thu thấp nhất theo vùng (LEFT JOIN + GROUP BY)
Yêu cầu: Liệt kê sản phẩm và doanh thu thấp nhất theo từng vùng (TerritoryID).
Gợi ý:
	- Sử dụng LEFT JOIN giữa bảng Sales.SalesOrderDetail, Production.Product, và Sales.SalesTerritory.
	- Sử dụng hàm MIN() để tìm giá trị doanh thu nhỏ nhất theo từng vùng.
*/
WITH doanhThuSanPham AS(
select P.ProductID,
    P.Name AS ProductName,
    ST.TerritoryID,
    ST.Name AS TerritoryName,
    SUM(SOD.LineTotal) AS tongDoanhThu
from production.product p
LEFT JOIN Sales.SalesOrderDetail sod on sod.ProductID = p.ProductID
LEFT JOIN Sales.SalesOrderHeader soh on soh.SalesOrderID = sod.SalesOrderID
LEFT JOIN Sales.SalesTerritory ST on ST.TerritoryID = soh.TerritoryID
Group by P.ProductID, P.Name,ST.TerritoryID,ST.Name
)

select *
from doanhThuSanPham D
where D.tongDoanhThu = ( select MIN(D2.tongDoanhThu)
					     from doanhThuSanPham D2
						 where D2.TerritoryID = D.TerritoryID) -- dùng để chỉ lấy các sản phẩm cùng vùng với sản phẩm đang xét, rồi mới tìm doanh thu nhỏ nhất.

/*
Bài tập 6: So sánh các khách hàng có hoặc không có doanh thu (FULL JOIN)
- Yêu cầu: Liệt kê danh sách khách hàng (CustomerID) và tổng doanh thu của họ. Nếu khách hàng không có doanh thu thì hiển thị doanh thu là NULL.
Gợi ý:
- Sử dụng FULL JOIN để kết hợp bảng Customer và SalesOrderHeader.
*/

select cus.CustomerID,p.firstName || ' ' || p.lastName as fullName, ROUND(Sum(sod.linetotal),2) as tongDoanhThu
from [Sales].[Customer] cus
full join [Sales].[SalesOrderHeader] soh on soh.CustomerID = cus.CustomerId
full join [Sales].[SalesOrderDetail] sod on sod.SalesOrderId = soh.salesOrderID
full join [Person].[Person] p on p.BusinessEntityID = cus.PersonID
group by cus.CustomerID,p.FirstName, p.LastName;

/*
Bài tập 7: Tìm các sản phẩm phổ biến theo nhóm sản phẩm (INNER JOIN + GROUP BY)
Yêu cầu: Liệt kê nhóm sản phẩm (ProductCategoryID), sản phẩm bán chạy nhất trong nhóm, và số lượng bán được.
	Gợi ý:
		- Kết hợp bảng Production.ProductCategory, Production.ProductSubcategory, và Production.Product với Sales.SalesOrderDetail.
*/

WITH ListSanPham AS(
select PC.ProductCategoryID,p.productId, p.name, SUM(SoD.OrderQty) AS SoLuongSanPham
from Production.ProductCategory PC
INNER JOIN Production.ProductSubcategory PSC ON PSC.ProductCategoryID = PC.ProductCategoryID
INNER JOIN Production.Product P on P.ProductSubcategoryID = PSC.ProductSubcategoryID
INNER JOIN Sales.SalesOrderDetail SoD on SoD.ProductID = P.ProductID
GROUP BY PC.ProductCategoryID,p.productId, p.name
)

Select L1.ProductCategoryID, L1.Name, L1.SoLuongSanPham
from ListSanPham L1
where L1.SoLuongSanPham = (Select MAX(L2.SoLuongSanPham)
						   from ListSanPham L2 
						   where L1.ProductCategoryID = L2.ProductCategoryID
						   );

/*
Bài 8: Danh sách tất cả nhân viên hiện tại và các nhân viên cũ
Sử dụng bảng HumanResources.EmployeeDepartmentHistory để tạo danh sách gồm:
	- Tất cả các nhân viên hiện tại (có giá trị EndDate là NULL).
	- Tất cả các nhân viên đã từng làm việc trong công ty (có giá trị EndDate không NULL).
    -> Kết hợp dữ liệu bằng UNION ALL và thêm cột để chỉ ra trạng thái nhân viên là "Hiện tại" hoặc "Cũ".
Gợi ý về tạo cột Trạng thái (Status) mới: ở trong statement Select khai báo cột mới có giá trị “Hiện tại” as Status ở bảng nhân viên hiện tại, 
tương tự ở bảng nhân viên cũ khai báo cột mới có giá trị “Cũ” as Status.
*/
-- sử dụng CONCAT_WS: để nối nhiều chuỗi thành một chuỗi, có thêm ký tự phân cách giữa các giá trị.
select EDH.BusinessEntityID AS EmployeeId,   CONCAT_WS(' ', P.FirstName, P.MiddleName, P.LastName) AS FullName, EDH.EndDate, N'Hiện tại' as status
from HumanResources.EmployeeDepartmentHistory EDH
JOIN [Person].[Person] P on P.BusinessEntityID = EDH.BusinessEntityID
WHERE EDH.EndDate IS NULL 

UNION ALL

select EDH.BusinessEntityID AS EmployeeId,   CONCAT_WS(' ', P.FirstName, P.MiddleName, P.LastName) AS FullName, EDH.EndDate, N'Cũ' as status
from HumanResources.EmployeeDepartmentHistory EDH
JOIN [Person].[Person] P on P.BusinessEntityID = EDH.BusinessEntityID
WHERE EDH.EndDate IS NOT NULL 

/*
Bài 9: Danh sách tất cả khách hàng và nhà cung cấp
Sử dụng bảng Sales.Customer và Purchasing.Vendor để tạo danh sách gồm:
	- Tất cả các khách hàng (từ bảng Sales.Customer).
	- Tất cả các nhà cung cấp (từ bảng Purchasing.Vendor).
-> Kết hợp dữ liệu bằng UNION, đồng thời thêm cột để phân biệt dữ liệu thuộc khách hàng hay nhà cung cấp.
*/
-- Sử dụng thêm COALESCE(): Thằng này dùng để để lấy giá trị đầu tiên khác NULL trong danh sách các giá trị được truyền vào.
-- NULLIF(..., ''): Chuyển tên rỗng thành NULL
-- LEFT JOIN Person.Person ->	Lấy họ tên khách hàng cá nhân
-- LEFT JOIN Sales.Store   ->	Lấy tên khách hàng là cửa hàng
select cus.CustomerID, COALESCE(NULLIF(CONCAT_WS(' ', P.FirstName, P.MiddleName, P.LastName), ''), S.Name) AS FullName,N'Khách hàng' AS Status
from Sales.Customer cus
left join person.person p on p.BusinessEntityID = cus.PersonID
left join Sales.Store S ON S.BusinessEntityID = cus.StoreID

UNION

select v.BusinessEntityID, v.Name AS FullName, N'Nhà cung cấp' AS Status
from Purchasing.Vendor v

