-- Bài tập 30/10/2026
/*
Bài 1: Xếp thứ tự đơn hàng theo ngày đặt hàng (ROW_NUMBER)
Yêu cầu: Lấy danh sách đơn hàng cùng thứ tự của chúng dựa trên ngày đặt hàng (OrderDate) cho từng khách hàng (CustomerID).
*/

Select 
	CustomerID,
	SalesOrderID,
	OrderDate,
	Row_Number() OVER ( -- Đánh số thứ tự 1, 2, 3...
	Partition by CustomerID -- 	Chia đơn hàng theo riêng từng khách hàng
	Order by OrderDate ASC, -- Ngày đặt hàng sớm nhất được đánh số 1
	SalesOrderID ASC -- Đảm bảo thứ tự xác định nếu hai đơn trùng ngày giờ
	) AS STT
FROM Sales.SalesOrderHeader
Order By CustomerID, STT;
/*
Bài 2: Xếp hạng khách hàng theo tổng doanh thu (RANK)
Yêu cầu: Xếp hạng các khách hàng dựa trên tổng doanh thu (SubTotal) của họ, theo thứ tự từ cao đến thấp.
*/

select 
	cus.CustomerID,
	Sum(SubTotal) as TongDoanhThu,
	RANK() OVER(order by Sum(SubTotal) DESC
	) AS XepHangDT	
from [Sales].[Customer] cus
join [Sales].[SalesOrderHeader] SOH on SOH.CustomerID =  cus.CustomerID
group by cus.CustomerID
order by TongDoanhThu DESC;

/*
Bài 3: Tính doanh thu lũy kế theo ngày (SUM với OVER)
Yêu cầu: Tính tổng doanh thu từng ngày(OrderDate) và doanh thu lũy kế theo thứ tự thời gian.
-- Phân tích: 
-- + Doanh thu từng ngày: Tổng doanh thu của tất cả đơn hàng trong ngày đó.
-- + Doanh thu lũy kế: Tổng doanh thu cộng dồn từ ngày đầu tiên đến ngày đang xét.
*/
-- CTE: Chọn ra ngày cũng như là doanh thu của ngày đó
With DoanhThuNgay as(
select 
	CAST(OrderDate AS Date) AS Ngay, -- Chỉ lấy ngày, bỏ giờ
	SUM(subtotal) as TongDoanhThuNgay -- Tổng doanh thu mỗi ngày
from Sales.SalesOrderHeader
group by CAST(OrderDate AS Date)
)

select 
	Ngay,
	TongDoanhThuNgay,
	SUM(TongDoanhThuNgay) Over(
	Order by Ngay ASC) as DoanhThuLuyKe
from DoanhThuNgay
ORDER BY Ngay;

/*
Bài 4: Tìm giá trị đơn hàng trước và sau (LAG, LEAD)
Yêu cầu: Lấy danh sách các đơn hàng, tính doanh thu của đơn hàng trước đó và sau đó so với đơn hàng hiện tại.
*/

-- Không yêu cầu từng khách hàng cho nên không cần partition by 
select 
	SalesOrderID, -- Mã đơn hàng
	CustomerID, -- Mã khách hàng
	OrderDate,  -- Ngày đặt hàng
	SubTotal AS DoanhThuHienTai, -- Doanh thu đơn hiện tại

	-- Lấy doanh thu đơn hàng đứng TRƯỚC
	LAG(SubTotal) OVER (
		ORDER BY OrderDate asc, SalesOrderID asc -- Ngày cũ nhất đứng trước, -- Nếu trùng ngày, xếp ID tăng dần
	) AS DoanhThuTruoc, 

	LEAD(SubTotal) OVER(
		ORDER BY OrderDate asc, SalesOrderID asc  -- Ngày cũ nhất đứng trước, -- Nếu trùng ngày, xếp ID tăng dần
	) AS DoanhThuSau
from sales.SalesOrderHeader
Order By OrderDate asc, SalesOrderID asc; -- Hiển thị ngày cũ đến mới, -- Nếu trùng ngày, xếp ID tăng dần

/*
Bài 5: Phân nhóm khách hàng thành 4 nhóm dựa trên doanh thu (NTILE)
Yêu cầu: Chia khách hàng thành 4 nhóm (quartiles) dựa trên tổng doanh thu (SubTotal), nhóm 1 là những khách hàng có doanh thu cao nhất.
-- NTILE(n) dùng để chia các dòng dữ liệu thành n nhóm có số lượng dòng gần bằng nhau, dựa trên thứ tự sắp xếp.
-- Nói đơn giản:
	-- + RANK() → Xếp hạng từng người.
	-- + NTILE() → Chia những người đó thành các nhóm theo thứ tự xếp hạng.
*/

-- CTE: Tổng doanh thu
WITH TongDoanhThu AS (
    SELECT
        CustomerID,                        -- Mã khách hàng
        SUM(SubTotal) AS TongTien          -- Tổng doanh thu của từng khách
    FROM Sales.SalesOrderHeader           -- Bảng đơn hàng
    GROUP BY CustomerID                   -- Gom theo từng khách hàng
)
SELECT
    CustomerID,                            -- Mã khách hàng
    TongTien,                              -- Tổng doanh thu
    NTILE(4) OVER (
        ORDER BY TongTien DESC,            -- Doanh thu cao nhất đứng đầu
                 CustomerID ASC           -- Xử lý khi doanh thu bằng nhau
    ) AS NhomKhachHang                     -- Chia thành 4 nhóm

FROM TongDoanhThu                          -- Lấy kết quả từ CTE
ORDER BY NhomKhachHang ASC,                -- Hiển thị nhóm 1 trước
         TongTien DESC;                   -- Trong nhóm, doanh thu cao trước


/*
Bài tập 6: Tìm sản phẩm bán chạy nhất trong từng nhóm sản phẩm (ROW_NUMBER)
Yêu cầu: Trong mỗi nhóm sản phẩm (ProductCategoryID), tìm sản phẩm có số lượng bán nhiều nhất. 
Sử dụng hàm ROW_NUMBER() để xếp hạng các sản phẩm theo số lượng bán trong từng nhóm(Dùng Partition by), chỉ hiển thị sản phẩm đứng đầu mỗi nhóm.
*/


-- CTE 1: Tính tổng số lượng bán của từng sản phẩm
With TongSoLuong AS(
	select 
		PC.ProductCategoryID, -- Mã nhóm sản phẩm
		P.ProductID,		  -- Mã sản phẩm
		P.Name AS TenSanPham, -- Tên sản phẩm
		SUM(SOD.OrderQty) AS SoLuongBan -- Tổng số lượng đã bán
	from Production.ProductCategory PC
	inner join Production.ProductSubcategory PSC
			ON PC.ProductCategoryID = PSC.ProductCategoryID
	inner join Production.Product P
			ON P.ProductSubcategoryID = PSC.ProductSubcategoryID
	inner join Sales.SalesOrderDetail SOD
			ON P.ProductID = SOD.ProductID
	group by PC.ProductCategoryID, 
		P.ProductID,		  
		P.Name
),

-- CT2: Đánh số thứ tự sản phẩm trong mỗi nhóm = cách sử dụng PARITION BY
XepHang AS( 
	Select
		ProductCategoryID,
		ProductID,
		TenSanPham,
		SoLuongBan,
		
		ROW_NUMBER() OVER (
			PARTITION BY ProductCategoryID  -- Chia theo từng nhóm
			ORDER BY SoLuongBan DESC,		-- Bán nhiều nhất đứng đầu
					 ProductID ASC			-- Nếu bằng nhau, ưu tiên ID nhỏ
					 ) AS STT
	from TongSoLuong
)

-- Lấy sản phẩm đứng đầu mỗi nhóm
SELECT
    ProductCategoryID,
    ProductID,
    TenSanPham,
    SoLuongBan
FROM XepHang
WHERE STT = 1;

/*
Bài tập 7: Tính tổng số ngày và tuần từ khi đơn hàng được tạo tới khi đơn hàng được giao
Trong bảng Sales.SalesOrderHeader, tính số ngày và số tuần kể từ ngày đơn hàng (OrderDate) đến thời điểm đơn hàng được giao (ShipDate)
*/

select 
	SalesOrderID,					 -- Mã đơn hàng
	CustomerID,                      -- Mã khách hàng
    OrderDate,                       -- Ngày đặt hàng
    ShipDate,
	DATEDIFF(
			DAY,					 -- Đơn vị tính: ngày
			OrderDate,				 -- Ngày bắt đầu
			ShipDate				 -- Ngày kết thúc
			) AS SoNgay,

	DATEDIFF(
			WEEK,					 -- Đơn vị tính: Tuần
			OrderDate,				 -- Ngày bắt đầu
			ShipDate				 -- Ngày kết thúc
			) AS SoTuan
from Sales.SalesOrderHeader
where ShipDate is not null;

/*
Bài tập 8: Tìm đơn hàng có ngày tạo là ngày cuối cùng của tháng
Lọc ra các đơn hàng trong bảng Sales.SalesOrderHeader có ngày đơn hàng (OrderDate) rơi vào ngày cuối cùng của tháng.
-- Sử dụng EOMONTH để lấy ngày cuối tháng.
*/
SELECT
    SalesOrderID,						-- Mã đơn hàng
    CustomerID,							-- Mã khách hàng
    OrderDate,							-- Ngày tạo đơn hàng
    EOMONTH(OrderDate) AS NgayCuoiThang -- Ngày cuối tháng tương ứng
FROM Sales.SalesOrderHeader         -- Bảng thông tin đơn hàng

WHERE CAST(OrderDate AS DATE)       -- Chuyển OrderDate về kiểu DATE
      = EOMONTH(OrderDate);         -- So sánh với ngày cuối tháng

/*
Bài tập 9: Tìm ngày có tổng doanh thu cao nhất trong từng quý của năm 2013
Từ bảng Sales.SalesOrderHeader, tìm ngày có tổng doanh thu (TotalDue) cao nhất trong từng quý của năm 2013.
-- DATEPART() dùng để lấy một phần của ngày tháng, chẳng hạn năm, tháng, ngày, quý, tuần hoặc giờ.
*/


-- CTE 1: Tính tổng doanh thu của từng ngày trong mỗi quý
WITH DoanhThuNgay AS (
    SELECT
        DATEPART(QUARTER, OrderDate) AS Quy, -- Xác định quý (1-4)
        CAST(OrderDate AS DATE) AS Ngay,     -- Bỏ giờ, chỉ giữ ngày
        SUM(TotalDue) AS TongDoanhThu        -- Tổng doanh thu từng ngày
    FROM Sales.SalesOrderHeader             -- Bảng đơn hàng
    WHERE OrderDate >= '20130101'           -- Từ ngày 01/01/2013
      AND OrderDate < '20140101'            -- Trước ngày 01/01/2014
    GROUP BY
        DATEPART(QUARTER, OrderDate),       -- Gom theo quý
        CAST(OrderDate AS DATE)             -- Gom theo từng ngày
),
-- CTE 2: Xếp thứ tự ngày có doanh thu cao nhất trong mỗi quý
XepHang AS (
    SELECT
        Quy,                                -- Quý
        Ngay,                               -- Ngày
        TongDoanhThu,                       -- Doanh thu ngày
        ROW_NUMBER() OVER (
            PARTITION BY Quy                -- Xếp riêng từng quý
            ORDER BY TongDoanhThu DESC,     -- Doanh thu cao nhất trước
                     Ngay ASC              -- Nếu bằng nhau, lấy ngày sớm
        ) AS STT
    FROM DoanhThuNgay
)
-- Lấy ngày đứng đầu trong từng quý
SELECT
    Quy,
    Ngay,
    TongDoanhThu
FROM XepHang
WHERE STT = 1                              -- Chỉ lấy ngày cao nhất
ORDER BY Quy ASC;                          -- Hiển thị từ quý 1 đến quý 4
