-- ====================================================================================================================================================--
-- Bài tập 29/10/2026 --

/*
Bài 1: Hàng tồn kho nhưng chưa bán được lần nào
Bảng: Production.Product, Production.ProductInventory, Production.ProductSubcategory, Sales.SalesOrderDetail
Liệt kê các sản phẩm có tồn kho nhưng chưa từng xuất hiện trong SalesOrderDetail. Hiển thị:
	- Tên sản phẩm, tên nhóm con (không có thì ghi 'Chưa phân loại')
	- Số vị trí kho đang chứa hàng
	- Tổng số lượng tồn
	- Giá trị tồn kho = tổng số lượng tồn × StandardCost
-> Lấy top 10 theo giá trị tồn kho giảm dần.
*/



-- Bước 1: Lấy danh sách sản phẩm có tồn kho, chưa cần kiểm tra đã bán hay chưa
select 
		p.productId, p.Name, PI.Quantity
from Production.product p
join Production.ProductInventory PI ON p.productID = PI.productID


-- Bước 2: Tính tổng tồn kho và số vị trí kho với điều kiện Pi.Quantity > 0: Vì điều kiện chỉ lấy những rows thực sự còn hàng
select 
		p.productId, p.Name, SUM(PI.Quantity) AS tongSoLuongTon
from Production.product p
join Production.ProductInventory PI ON p.productID = PI.productID
where PI.Quantity > 0
group by p.productId, p.Name


-- Bước 3: Lấy tên nhóm con của sản phẩm | Sử dụng COALESCE để xử lý NULL và đếm vị trí của kho không trùng sử dụng COUNT(DISTINCT Pi.Location)
select 
		p.productId, p.Name, SUM(PI.Quantity) AS tongSoLuongTon,
		COUNT(DISTINCT Pi.LocationID) AS SoViTriKho,
		COALESCE(PSC.Name, N'Chưa phân loại') AS TenNhomCon -- Có nghĩa là nếu PSC.Name có giá trị thì lấy tên nhóm con, nếu NULL thì ghi Chưa phân loại
from Production.product p
join Production.ProductInventory PI ON p.productID = PI.productID
left join Production.ProductSubcategory PSC on P.ProductSubcategoryID = PSC.ProductSubcategoryID -- LEFT JOIN để giữ lại sản phẩm ngay cả khi không có nhóm con
where PI.Quantity > 0
group by p.productId, p.Name, PSC.Name


-- Bước 4 — Sử dụng NOT EXISTS để lọc sản phẩm chưa bán --
select 
		p.productId, p.Name, SUM(PI.Quantity) AS tongSoLuongTon,
		COUNT(DISTINCT Pi.LocationID) AS SoViTriKho,
		COALESCE(PSC.Name, N'Chưa phân loại') AS TenNhomCon -- Có nghĩa là nếu PSC.Name có giá trị thì lấy tên nhóm con, nếu NULL thì ghi Chưa phân loại
from Production.product p
join Production.ProductInventory PI ON p.productID = PI.productID
left join Production.ProductSubcategory PSC on P.ProductSubcategoryID = PSC.ProductSubcategoryID -- LEFT JOIN để giữ lại sản phẩm ngay cả khi không có nhóm con
where PI.Quantity > 0
	AND NOT EXISTS ( select 1
					 from Sales.SalesOrderDetail sod
					 where p.productID = sod.productID)
group by p.productId, p.Name, PSC.Name


-- Bước 5 — Tính giá trị tồn kho (Giá trị tồn kho = Tổng số lượng tồn × StandardCost) -> và kết quả cuối cùng
SELECT TOP 10
    P.ProductID,                          -- Mã sản phẩm
    P.Name AS TenSanPham,                 -- Tên sản phẩm
    COALESCE(
        PSC.Name, N'Chưa phân loại'
    ) AS TenNhomCon,                      -- Tên nhóm con, xử lý NULL
    COUNT(DISTINCT PI.LocationID)
        AS SoViTriKho,                    -- Số vị trí đang chứa hàng
    SUM(PI.Quantity)
        AS TongSoLuongTon,                -- Tổng số lượng tồn
    SUM(PI.Quantity * P.StandardCost)
        AS GiaTriTonKho                   -- Tổng giá trị tồn kho
FROM Production.Product P
INNER JOIN Production.ProductInventory PI
    ON P.ProductID = PI.ProductID         -- Ghép sản phẩm với tồn kho
LEFT JOIN Production.ProductSubcategory PSC
    ON P.ProductSubcategoryID = PSC.ProductSubcategoryID
                                           -- Giữ cả SP chưa phân loại
WHERE PI.Quantity > 0                     -- Vị trí kho còn hàng
    AND NOT EXISTS (
        SELECT 1
        FROM Sales.SalesOrderDetail SOD
        WHERE SOD.ProductID = P.ProductID -- Kiểm tra lịch sử bán
    )                                     -- Chỉ giữ SP chưa từng bán
GROUP BY
    P.ProductID,                          -- Gom theo mã sản phẩm
    P.Name,                               -- Tên sản phẩm
    PSC.Name                              -- Tên nhóm con
ORDER BY GiaTriTonKho DESC;               -- Giá trị tồn kho cao nhất trước


Bài 2: Chi tiêu mua hàng theo nhà cung cấp -- có LEFT JOIN, COUNT(DISTINCT), COALESCE, NULLIF, CASE WHEN và CTE.--

Bảng: Purchasing.Vendor, Purchasing.PurchaseOrderHeader, Purchasing.PurchaseOrderDetail

Với mọi nhà cung cấp đang hoạt động (ActiveFlag = 1 - Nằm trong bảng Vendor), kể cả nhà cung cấp không có đơn mua nào trong năm 2013, hiển thị:

	- Tên nhà cung cấp, CreditRating -- Nằm trong bảng Vendor
	- Số đơn mua và tổng giá trị mua (LineTotal) trong năm 2013 (không có thì là 0 -- Dùng leftjoin) -- nằm trong PurchaseOrderDetail 
	- Tổng số lượng nhận về (ReceivedQty) và tổng số lượng bị loại (RejectedQty) -- Nằm trong PurchaseOrderDetail
	- Tỷ lệ hàng bị loại (%), không có hàng nhận thì hiển thị NULL
	- Cột phân loại: 'Không giao dịch', 'Chất lượng kém' (tỷ lệ loại > 3%), 'Ổn định'
-> Chỉ giữ nhóm 'Chất lượng kém' hoặc 'Không giao dịch'.
-- Bước 1 — Lấy danh sách nhà cung cấp đang hoạt động -- \
select V.BusinessEntityID AS VendorID, -- Mã nhà cung cấp
	   V.Name AS TenNhaCungCap,	-- Tên nhà cung cấp
	   V.CreditRating -- -- Xếp hạng tín dụng
from Purchasing.Vendor V
where ActiveFlag = 1 --  -- Chỉ lấy NCC đang hoạt động

-- Bước 2 — Kết hợp với bảng đơn mua hàng
select V.BusinessEntityID AS VendorID, -- Mã nhà cung cấp
	   V.Name AS TenNhaCungCap,	-- Tên nhà cung cấp
	   V.CreditRating -- -- Xếp hạng tín dụng
from Purchasing.Vendor V
left join Purchasing.PurchaseOrderHeader poh on poh.VendorID = v.BusinessEntityID -- Điều kiện YEAR(POH.OrderDate) = 2013 trong WHERE sẽ loại những nhà cung cấp không có đơn năm 2013, 
											AND POH.OrderDate >= '20130101' -- vì POH.OrderDate của họ là NULL.
											AND POH.OrderDate < '20140101'
where ActiveFlag = 1 --  -- Chỉ lấy NCC đang hoạt động


-- Bước 3 — Đếm số đơn mua của từng nhà cung cấp
select V.BusinessEntityID AS VendorID, -- Mã nhà cung cấp
	   V.Name AS TenNhaCungCap,	-- Tên nhà cung cấp
	   V.CreditRating, -- -- Xếp hạng tín dụng
	   COUNT(DISTINCT poh.PurchaseOrderID) as SoDonMua
from Purchasing.Vendor V
left join Purchasing.PurchaseOrderHeader poh on poh.VendorID = v.BusinessEntityID -- Điều kiện YEAR(POH.OrderDate) = 2013 trong WHERE sẽ loại những nhà cung cấp không có đơn năm 2013, 
											AND POH.OrderDate >= '20130101' -- vì POH.OrderDate của họ là NULL.
											AND POH.OrderDate < '20140101'
where ActiveFlag = 1 --  -- Chỉ lấy NCC đang hoạt động
group by V.BusinessEntityID, 
	   V.Name,
	   V.CreditRating


-- Bước 4 — JOIN với PurchaseOrderDetail và tính tổng giá trị mua
select V.BusinessEntityID AS VendorID, -- Mã nhà cung cấp
	   V.Name AS TenNhaCungCap,	-- Tên nhà cung cấp
	   V.CreditRating, -- -- Xếp hạng tín dụng
	   COUNT(DISTINCT poh.PurchaseOrderID) as SoDonMua,
	   COALESCE(SUM(pod.LineTotal),0) as TongGiaTriMua
from Purchasing.Vendor V
left join Purchasing.PurchaseOrderHeader poh on poh.VendorID = v.BusinessEntityID -- Điều kiện YEAR(POH.OrderDate) = 2013 trong WHERE sẽ loại những nhà cung cấp không có đơn năm 2013, 
											AND POH.OrderDate >= '20130101' -- vì POH.OrderDate của họ là NULL.
											AND POH.OrderDate < '20140101'
left join Purchasing.PurchaseOrderDetail pod on poh.PurchaseOrderID = pod.PurchaseOrderID
where ActiveFlag = 1 --  -- Chỉ lấy NCC đang hoạt động
group by V.BusinessEntityID, 
	   V.Name,
	   V.CreditRating

-- Bước 5 — Tính số lượng nhận và số lượng bị loại
select V.BusinessEntityID AS VendorID, -- Mã nhà cung cấp
	   V.Name AS TenNhaCungCap,	-- Tên nhà cung cấp
	   V.CreditRating, -- -- Xếp hạng tín dụng
	   COUNT(DISTINCT poh.PurchaseOrderID) as SoDonMua,
	   COALESCE(SUM(pod.LineTotal),0) as TongGiaTriMua,
	   COALESCE(SUM(pod.ReceivedQty), 0) as TongSoLuongNhan,
	   COALESCE(SUM(pod.RejectedQty), 0) as TongSoLuongLoai
from Purchasing.Vendor V
left join Purchasing.PurchaseOrderHeader poh on poh.VendorID = v.BusinessEntityID -- Điều kiện YEAR(POH.OrderDate) = 2013 trong WHERE sẽ loại những nhà cung cấp không có đơn năm 2013, 
											AND POH.OrderDate >= '20130101' -- vì POH.OrderDate của họ là NULL.
											AND POH.OrderDate < '20140101'
left join Purchasing.PurchaseOrderDetail pod on poh.PurchaseOrderID = pod.PurchaseOrderID
where ActiveFlag = 1 --  -- Chỉ lấy NCC đang hoạt động
group by V.BusinessEntityID, 
	   V.Name,
	   V.CreditRating;



-- Bước 7 — Phân loại nhà cung cấp bằng CASE WHEN | Kết quả cuối cùng
WITH ThongKe AS (
    SELECT
        V.BusinessEntityID AS VendorID,
        V.Name AS TenNhaCungCap,
        V.CreditRating,
        -- Đếm số đơn mua không trùng
        COUNT(DISTINCT POH.PurchaseOrderID) AS SoDonMua,
        -- Tổng giá trị mua, không có thì trả 0
        COALESCE(SUM(POD.LineTotal), 0) AS TongGiaTriMua,
        -- Tổng số hàng nhận được
        COALESCE(SUM(POD.ReceivedQty), 0) AS TongSoLuongNhan,
        -- Tổng số hàng bị loại
        COALESCE(SUM(POD.RejectedQty), 0) AS TongSoLuongBiLoai,
        -- Tỷ lệ bị loại (%), tránh chia cho 0
        100.0 * SUM(POD.RejectedQty)
              / NULLIF(SUM(POD.ReceivedQty), 0) AS TyLeBiLoai
    FROM Purchasing.Vendor V
    -- Giữ tất cả NCC, kể cả không có đơn trong 2013
    LEFT JOIN Purchasing.PurchaseOrderHeader POH
        ON V.BusinessEntityID = POH.VendorID
        AND POH.OrderDate >= '20130101'
        AND POH.OrderDate < '20140101'
    -- Lấy chi tiết các đơn mua năm 2013
    LEFT JOIN Purchasing.PurchaseOrderDetail POD
        ON POH.PurchaseOrderID = POD.PurchaseOrderID
    -- Chỉ lấy NCC đang hoạt động
    WHERE V.ActiveFlag = 1
    -- Gom dữ liệu theo từng nhà cung cấp
    GROUP BY
        V.BusinessEntityID,
        V.Name,
        V.CreditRating
),
-- CTE 2: Phân loại dựa vào kết quả ThongKe
PhanLoaiNCC AS (
    SELECT
        *,
        CASE
            WHEN SoDonMua = 0
                THEN N'Không giao dịch'
            WHEN TyLeBiLoai > 3
                THEN N'Chất lượng kém'
            ELSE N'Ổn định'
        END AS PhanLoai
    FROM ThongKe
)
-- Truy vấn cuối: chỉ giữ 2 nhóm theo yêu cầu
SELECT *
FROM PhanLoaiNCC
WHERE PhanLoai IN (
    N'Không giao dịch',
    N'Chất lượng kém'
); --> Với những bài có yêu cầu thống kê → tính tỷ lệ → phân loại → lọc theo loại, hãy nghĩ ngay đến việc sử dụng nhiều CTE