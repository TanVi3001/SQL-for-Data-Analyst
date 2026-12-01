# 45 bài tập SQL với AdventureWorks2025

Bộ bài tập dành cho **SQL Server / T-SQL**, dùng dữ liệu trong `AdventureWorks2025.bak` của bạn. Tên bảng, cột, khoảng ngày và các mốc kết quả đã được kiểm tra trực tiếp trên database `AdventureWorks2025` trên máy. Lịch sử restore xác nhận database được khôi phục từ `D:\DataAnalystVTI\SQL\AdventureWorks2025.bak`.

Không cần tạo dữ liệu mẫu. Bài 01–43 truy vấn dữ liệu sẵn có; bài 44–45 luyện DDL/DML trên bảng tạm sao chép từ dataset. Tài liệu gồm đề bài, gợi ý và kết quả đối chiếu, không kèm lời giải đầy đủ.

## 1. Chuẩn bị và quy ước

Mở SSMS, kết nối instance có database `AdventureWorks2025`, rồi chạy:

```sql
USE AdventureWorks2025;
GO

SELECT DB_NAME() AS CurrentDatabase;

SELECT
    MIN(OrderDate) AS FirstOrderDate,
    MAX(OrderDate) AS LastOrderDate,
    COUNT(*) AS OrderCount
FROM Sales.SalesOrderHeader;
```

Kết quả: **31.465 đơn**, từ **2022-05-30** đến **2025-06-29**. Tên phiên bản “2025” không có nghĩa toàn bộ dữ liệu thuộc năm 2025. Nếu kết quả khác, kiểm tra database đang chọn và việc dữ liệu đã bị chỉnh sửa hay chưa.

**Cách làm:** lưu lời giải trong một file `.sql`, đánh dấu `-- Bài 01`, `-- Bài 02`… Làm lần lượt từng nhóm, mỗi buổi khoảng 5–8 bài. Mở phần gợi ý và mốc kết quả sau khi tự thử.

**Quy ước cho toàn bộ đề:**

- “Đơn đã giao” là `Sales.SalesOrderHeader.Status = 5` (Shipped). Dataset hiện có cả **31.465 đơn ở trạng thái 5**; bài phân loại trạng thái có thể chỉ trả một nhóm.
- Trừ khi đề ghi **toàn bộ lịch sử**, bài báo cáo doanh thu dùng **năm 2024**: `OrderDate >= '20240101' AND OrderDate < '20250101'` và `Status = 5`.
- Doanh thu từ header dùng **SubTotal**, chưa gồm thuế và vận chuyển. Tiền khách phải trả là **TotalDue = SubTotal + TaxAmt + Freight**.
- Doanh thu theo sản phẩm/danh mục dùng **Sales.SalesOrderDetail.LineTotal**. Công thức: `OrderQty * UnitPrice * (1 - UnitPriceDiscount)`. UnitPriceDiscount là tỷ lệ giảm, không phải số tiền giảm.
- `Production.Product.ListPrice` là giá niêm yết, không thay thế `SalesOrderDetail.UnitPrice` để tính tiền bán. Giữ nguyên đơn vị tiền trong dataset; không coi là VND hay tự quy đổi tiền tệ.
- Chỉ làm tròn kết quả cuối về 2 chữ số thập phân. Khi đối soát SubTotal với tổng LineTotal, cho phép sai lệch tối đa **0,01 mỗi đơn** vì độ chính xác lưu trữ khác nhau.
- Khách hàng được định danh bằng **Sales.Customer.CustomerID**. Không thay bằng PersonID hoặc StoreID khi đếm khách mua.
- Dùng **OrderDate** để phân tích tháng mua. ModifiedDate của Customer không phải ngày đăng ký.
- Bài lọc sản phẩm hoặc mô tả bảng không áp dụng bộ lọc năm của đơn hàng. Bài nêu phạm vi riêng thì làm theo phạm vi đó.

## 2. Bản đồ bảng và cột

| Bảng | Vai trò | Cột quan trọng | Số dòng |
|---|---|---|---:|
| `Production.Product` | Sản phẩm | ProductID, Name, ProductNumber, Color, ListPrice, StandardCost, ProductSubcategoryID | 504 |
| `Production.ProductSubcategory` | Danh mục con | ProductSubcategoryID, ProductCategoryID, Name | 37 |
| `Production.ProductCategory` | Danh mục chính | ProductCategoryID, Name | 4 |
| `Sales.SalesOrderHeader` | Một dòng mỗi đơn | SalesOrderID, CustomerID, OrderDate, ShipDate, Status, OnlineOrderFlag, TerritoryID, SubTotal, TaxAmt, Freight, TotalDue | 31.465 |
| `Sales.SalesOrderDetail` | Dòng sản phẩm trong đơn | SalesOrderID, SalesOrderDetailID, ProductID, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal | 121.317 |
| `Sales.Customer` | Tài khoản khách hàng | CustomerID, PersonID, StoreID, TerritoryID, AccountNumber | 19.820 |
| `Person.Person` | Thông tin người | BusinessEntityID, FirstName, MiddleName, LastName | 19.972 |
| `Sales.Store` | Thông tin cửa hàng | BusinessEntityID, Name | 701 |
| `Sales.SalesTerritory` | Vùng bán hàng | TerritoryID, Name, CountryRegionCode, [Group] | 10 |

**Đường JOIN chính:**

```text
Sales.Customer.CustomerID             = Sales.SalesOrderHeader.CustomerID
Sales.SalesOrderHeader.SalesOrderID    = Sales.SalesOrderDetail.SalesOrderID
Sales.SalesOrderDetail.ProductID      = Production.Product.ProductID
Production.Product.ProductSubcategoryID
                                     = Production.ProductSubcategory.ProductSubcategoryID
Production.ProductSubcategory.ProductCategoryID
                                     = Production.ProductCategory.ProductCategoryID
Sales.Customer.PersonID              = Person.Person.BusinessEntityID
Sales.Customer.StoreID               = Sales.Store.BusinessEntityID
Sales.SalesOrderHeader.TerritoryID    = Sales.SalesTerritory.TerritoryID
```

**Điểm dễ nhầm:**

- Tên sản phẩm là `Production.Product.Name`, không có cột ProductName trong bảng gốc.
- Product có thể thiếu Color hoặc ProductSubcategoryID. Dùng LEFT JOIN khi cần giữ mọi sản phẩm.
- Customer không có FullName hoặc City. JOIN Person/Store khi cần tên; CustomerID không phải khóa để JOIN trực tiếp với BusinessEntityID.
- Customer có thể có cả PersonID và StoreID. Khi đề cần tên đại diện, ưu tiên Store.Name nếu có StoreID; nếu không thì ghép tên Person.
- Doanh thu theo vùng dùng **SalesOrderHeader.TerritoryID**, là vùng của đơn, không thay bằng vùng hiện tại trên Customer.
- Khóa chính của SalesOrderDetail là **(SalesOrderID, SalesOrderDetailID)**; không giả định (SalesOrderID, ProductID) là khóa chính.
- Viết `[Group]` trong ngoặc vuông khi dùng cột này trên SalesTerritory.
- JOIN header/detail làm một đơn lặp lại trên nhiều dòng. Không SUM(SubTotal) trực tiếp trên tập đã JOIN đó.

## 3. Nhóm A — SELECT, WHERE, NULL và sắp xếp

- [ ] **Bài 01 — Khám phá dữ liệu.** Xem 10 dòng đầu của Product, SalesOrderHeader và SalesOrderDetail. Chọn cột nghiệp vụ, sắp xếp theo khóa chính; không lấy XML hoặc rowguid. Xác định bảng nào có một dòng mỗi đơn và bảng nào có nhiều dòng mỗi đơn.
- [ ] **Bài 02 — Chọn cột và bí danh.** Lấy ProductID, Name, ProductNumber, ListPrice từ Product. Đặt bí danh Name thành ProductName và ListPrice thành GiaNiemYet.
- [ ] **Bài 03 — Kết hợp điều kiện.** Lấy sản phẩm có ListPrice từ 100 đến 1.000, gồm hai đầu mút, và Color là Black hoặc Red. Sắp xếp giá giảm dần, ProductID tăng dần khi bằng giá.
- [ ] **Bài 04 — LIKE.** Tìm sản phẩm có tên bắt đầu bằng `Mountain-`. Viết truy vấn khác tìm sản phẩm có tên chứa `Helmet`. Trả ProductID, Name, ListPrice.
- [ ] **Bài 05 — NULL.** Tìm sản phẩm chưa có Color. Viết phiên bản hiển thị Color là `Unknown` khi NULL, không sửa dữ liệu. Giải thích vì sao `Color = NULL` không trả kết quả mong muốn.
- [ ] **Bài 06 — Lọc ngày.** Lấy đơn đã giao năm 2024: SalesOrderID, OrderDate, CustomerID, SubTotal, TotalDue. Dùng khoảng ngày có cận trên mở, không dùng YEAR trong WHERE.
- [ ] **Bài 07 — TOP và đồng giá.** Lấy đúng 5 sản phẩm có ListPrice cao nhất, phá hòa bằng ProductID tăng dần. Viết truy vấn khác lấy danh sách Color không trùng và không NULL.
- [ ] **Bài 08 — CASE.** Gắn nhãn theo thứ tự: ListPrice = 0 là `Chưa có giá bán`; trên 0 và dưới 500 là `Dưới 500`; từ 500 đến dưới 2.000 là `500 đến dưới 2000`; còn lại là `Từ 2000`. Xuất ProductID, Name, ListPrice và nhãn.

## 4. Nhóm B — Aggregate, GROUP BY và HAVING

- [ ] **Bài 09 — Tổng quan giá.** Trả một dòng gồm số sản phẩm, giá thấp nhất, cao nhất, giá trung bình và SUM(StandardCost). Viết thêm phiên bản chỉ tính sản phẩm ListPrice > 0. Giải thích vì sao SUM(StandardCost) này không phải tổng giá trị tồn kho.
- [ ] **Bài 10 — COUNT và NULL.** So sánh COUNT(*), COUNT(Color), COUNT(ProductSubcategoryID) và COUNT(DISTINCT Color) trên Product. Giải thích sự khác nhau.
- [ ] **Bài 11 — Trạng thái đơn.** Trên toàn bộ lịch sử, đếm đơn theo Status và thêm mô tả bằng CASE: 1 In process; 2 Approved; 3 Backordered; 4 Rejected; 5 Shipped; 6 Cancelled. Giải thích vì sao kết quả hiện tại không có đủ 6 dòng.
- [ ] **Bài 12 — Báo cáo năm.** Với đơn đã giao trên toàn bộ lịch sử, tính từng năm: số đơn, số khách mua khác nhau, SUM(SubTotal), SUM(TotalDue). Sắp xếp năm tăng dần.
- [ ] **Bài 13 — Doanh thu tháng.** Năm 2024, tính từng tháng: số đơn, số khách mua khác nhau và doanh thu SubTotal. Dùng ngày đầu tháng làm khóa nhóm, thay vì chỉ dùng số tháng.
- [ ] **Bài 14 — HAVING.** Tìm khách có doanh thu SubTotal năm 2024 từ 100.000 trở lên. Trả CustomerID, số đơn, doanh thu; sắp xếp doanh thu giảm dần, CustomerID tăng dần. Giải thích phần nào thuộc WHERE và phần nào thuộc HAVING.
- [ ] **Bài 15 — Tổng hợp có điều kiện.** Năm 2024, chia theo OnlineOrderFlag: 1 Online, 0 Offline. Tính số đơn, doanh thu và AOV = SUM(SubTotal) / số đơn mỗi nhóm. Viết thêm truy vấn một dòng với OnlineRevenue và OfflineRevenue bằng SUM(CASE...).

## 5. Nhóm C — JOIN và bản ghi chưa có quan hệ

- [ ] **Bài 16 — Đơn, khách và vùng.** Lấy mọi đơn đã giao năm 2024 kèm SalesOrderID, OrderDate, CustomerID, AccountNumber của Customer, TerritoryName, SubTotal. Giữ đơn nếu thiếu vùng; kết quả vẫn một dòng mỗi đơn.
- [ ] **Bài 17 — Tên khách hàng.** Hiển thị đủ Customer với CustomerID, AccountNumber, PersonID, StoreID, CustomerName. Nếu có StoreID thì dùng Store.Name; nếu không thì ghép FirstName, MiddleName, LastName, xử lý MiddleName NULL; nếu không có tên thì dùng `Unknown`. Dùng LEFT JOIN và kiểm tra không tăng số dòng.
- [ ] **Bài 18 — Chi tiết bán hàng.** JOIN header, detail, Product, chỉ lấy đơn đã giao năm 2024. Trả SalesOrderID, SalesOrderDetailID, OrderDate, CustomerID, ProductID, ProductName, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal. Thêm cột tự tính thành tiền để so với LineTotal.
- [ ] **Bài 19 — Cây danh mục.** Hiển thị đủ sản phẩm với ProductID, ProductName, SubcategoryName, CategoryName. Sản phẩm thiếu phân loại vẫn có mặt, tên phân loại hiển thị `Chưa phân loại`. Dùng alias để phân biệt ba cột Name.
- [ ] **Bài 20 — Khách có 0 đơn trong năm.** Trả đủ 19.820 Customer, kèm số đơn đã giao năm 2024 và SUM(SubTotal). Khách không mua trong năm có cả hai chỉ tiêu bằng 0. Không JOIN detail nếu chưa cần thông tin sản phẩm.
- [ ] **Bài 21 — Khách chưa từng đặt đơn.** Dùng LEFT JOIN tìm khách không có bất kỳ đơn nào trên toàn bộ lịch sử, bất kể Status. So sánh ý nghĩa với số đơn bằng 0 ở bài 20.
- [ ] **Bài 22 — Sản phẩm chưa bán.** Tìm sản phẩm chưa xuất hiện trong đơn đã giao nào trên toàn bộ lịch sử. Dùng LEFT JOIN với tập ProductID đã bán; giữ cả sản phẩm hoàn toàn chưa có detail.
- [ ] **Bài 23 — Doanh thu danh mục.** Năm 2024, tính ProductCategoryID, CategoryName, số lượng bán và SUM(LineTotal). Giữ mọi danh mục, không phát sinh là 0. Kiểm tra riêng có dòng bán nào thiếu danh mục không để tránh bỏ sót khi đối soát tổng.
- [ ] **Bài 24 — Doanh thu vùng.** Năm 2024, trả đủ SalesTerritory với TerritoryID, Name, CountryRegionCode, [Group], số đơn đã giao và SUM(SubTotal). Vùng không có đơn hiển thị 0. Tính từ header để tránh nhân lặp tiền đơn.

## 6. Nhóm D — Subquery, EXISTS và tập hợp

- [ ] **Bài 25 — Giá trên trung bình.** Tìm sản phẩm có ListPrice cao hơn trung bình ListPrice của các sản phẩm có ListPrice > 0. Ghi rõ tập tính trung bình, không để giá 0 làm đổi ý nghĩa so sánh.
- [ ] **Bài 26 — So với danh mục con.** Dùng correlated subquery tìm sản phẩm có giá cao hơn trung bình của chính ProductSubcategoryID đó. Cả sản phẩm đầu ra và tập tính trung bình phải có ListPrice > 0; loại sản phẩm chưa có ProductSubcategoryID.
- [ ] **Bài 27 — EXISTS.** Tìm khách đã mua ít nhất một sản phẩm thuộc danh mục `Bikes` năm 2024 qua đơn đã giao. Mỗi CustomerID xuất hiện một lần dù mua nhiều xe hoặc nhiều đơn.
- [ ] **Bài 28 — NOT EXISTS.** Tìm khách không có đơn đã giao năm 2024 bằng NOT EXISTS. Đối chiếu với các dòng số đơn 0 ở bài 20; giải thích vì sao khác khách chưa từng đặt đơn ở bài 21.
- [ ] **Bài 29 — Đơn lớn hơn trung bình.** Trong các đơn đã giao năm 2024, tìm đơn có SubTotal lớn hơn SubTotal trung bình của chính tập đó. Trả SalesOrderID, OrderDate, CustomerID, SubTotal.
- [ ] **Bài 30 — Top khách.** Dùng CTE hoặc derived table tổng hợp SubTotal theo CustomerID năm 2024, lấy đúng 10 khách doanh thu cao nhất. Phá hòa bằng CustomerID nhỏ hơn. Ghép tên theo quy tắc bài 17 sau khi tổng hợp.
- [ ] **Bài 31 — UNION và UNION ALL.** Tập A là CustomerID mua qua đơn đã giao năm 2023; tập B tương tự cho năm 2024. Mỗi tập không trùng nội bộ. Ghép bằng UNION rồi UNION ALL; giải thích chênh lệch số dòng theo khách mua cả hai năm.

## 7. Nhóm E — Hàm ngày, CTE và window function

- [ ] **Bài 32 — Thời gian giao.** Trên toàn bộ lịch sử đơn đã giao có ShipDate, tính DATEDIFF theo ngày từ OrderDate đến ShipDate. Tìm mọi đơn có số ngày lớn nhất. Giải thích vì sao không dùng ModifiedDate thay OrderDate.
- [ ] **Bài 33 — Đơn mới nhất mỗi khách.** Dùng ROW_NUMBER lấy đúng một đơn đã giao mới nhất mỗi khách trên toàn bộ lịch sử. Nếu cùng OrderDate, chọn SalesOrderID lớn hơn. Trả CustomerID, SalesOrderID, OrderDate, SubTotal; không cần bổ sung khách chưa có đơn.
- [ ] **Bài 34 — Xếp hạng sản phẩm.** Tổng hợp LineTotal năm 2024 cho từng sản phẩm có danh mục chính; sản phẩm chưa bán có doanh thu 0. DENSE_RANK theo doanh thu giảm dần trong mỗi ProductCategoryID, lấy hạng <= 3. Giữ đồng hạng, không thêm ProductID vào biểu thức xếp hạng. Loại sản phẩm chưa phân loại khỏi bài này.
- [ ] **Bài 35 — Doanh thu lũy kế.** Dùng CTE tổng hợp SubTotal theo 12 tháng năm 2024, sau đó SUM OVER tính lũy kế từ đầu năm. Ghi rõ khung `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, sắp xếp bằng ngày đầu tháng.
- [ ] **Bài 36 — Tăng trưởng tháng.** Từ doanh thu tháng năm 2024, dùng LAG lấy tháng trước, tính chênh lệch và phần trăm tăng/giảm. Tháng 01 trả NULL vì chỉ xét năm 2024; mẫu số bằng 0 cũng trả NULL bằng NULLIF.
- [ ] **Bài 37 — Tỷ trọng vùng.** Từ bài 24, dùng SUM OVER tính tổng doanh thu các vùng và tỷ trọng mỗi vùng. Dùng số chưa làm tròn; tổng tỷ trọng trước làm tròn bằng 100% nếu toàn bộ đơn trong phạm vi đã có vùng.
- [ ] **Bài 38 — Chuyển dòng thành cột.** Tạo báo cáo SubTotal năm 2024, mỗi dòng một TerritoryID/Name, cột từ tháng 01 đến 12. Giữ đủ 10 vùng, ô không phát sinh là 0. Dùng PIVOT hoặc SUM(CASE...).

## 8. Nhóm F — Mini project phân tích dữ liệu

### Bài 39 — Báo cáo kinh doanh năm 2024

- [ ] Mỗi tháng một dòng: MonthStart, OrderCount, PurchasingCustomers, Revenue, AOV, UnitsSold.
- [ ] OrderCount đếm đơn đã giao; PurchasingCustomers đếm CustomerID khác nhau; Revenue dùng SubTotal; AOV = Revenue / OrderCount; UnitsSold là SUM(OrderQty) của các đơn đó.
- [ ] Tổng hợp detail theo SalesOrderID trước khi JOIN nếu muốn lấy số lượng bán cùng chỉ tiêu header. Mỗi đơn chỉ đóng góp SubTotal một lần.
- [ ] Giữ đủ 12 tháng; viết 3 nhận xét về tháng doanh thu cao nhất, thấp nhất và sự khác nhau giữa tăng số đơn với tăng AOV.

**Đầu ra:** bảng 12 dòng và nhận xét bằng comment SQL. AOV năm không phải trung bình đơn giản của 12 AOV tháng.

### Bài 40 — Khách mới và khách quay lại

- [ ] Từ **toàn bộ lịch sử** đơn đã giao, xác định FirstPurchaseDate từng CustomerID.
- [ ] Từng tháng năm 2024: khách mới có tháng mua đầu tiên trùng tháng báo cáo; khách quay lại mua trong tháng và đã mua từ tháng trước.
- [ ] Mỗi khách thuộc đúng một nhóm trong một tháng, bất kể số đơn. Khách chưa mua không được tính.
- [ ] Kiểm tra NewCustomers + ReturningCustomers = PurchasingCustomers mỗi tháng.

**Đầu ra:** MonthStart, NewCustomers, ReturningCustomers, PurchasingCustomers. Không chỉ lọc năm 2024 trước khi tìm lần mua đầu tiên, vì sẽ coi nhầm khách cũ là khách mới.

### Bài 41 — RFM với ngày phân tích cố định

- [ ] Khai báo `@AsOfDate DATE = '20250701'`. Dùng toàn bộ đơn đã giao có OrderDate < @AsOfDate.
- [ ] Mỗi khách từng mua một dòng: CustomerID, LastPurchaseDate, Recency, Frequency, Monetary.
- [ ] Recency = DATEDIFF theo ngày từ lần mua cuối đến @AsOfDate; Frequency = số đơn; Monetary = SUM(SubTotal).
- [ ] CASE theo thứ tự: `VIP` nếu Frequency >= 3 và Monetary >= 10000; nếu chưa là VIP và Recency > 180 thì `Cần chăm sóc`; còn lại `Thông thường`.
- [ ] Thêm tên đại diện khách và đếm khách từng nhóm. Không để Frequency tăng do JOIN detail.

**Đầu ra:** bảng RFM và bảng tổng hợp nhóm. Quy tắc phân nhóm dùng để luyện SQL, không phải mô hình khách hàng đã kiểm chứng cho doanh nghiệp.

### Bài 42 — Cohort theo tháng mua đầu tiên

- [ ] Tìm tháng mua đầu tiên từ **toàn bộ lịch sử** đơn đã giao. Chỉ chọn cohort có tháng mua đầu tiên trong năm 2024.
- [ ] ActivityMonth là ngày đầu tháng có đơn đã giao, chỉ quan sát đến hết **2024-12-31**.
- [ ] MonthIndex = DATEDIFF theo tháng từ CohortMonth đến ActivityMonth, bắt đầu bằng 0. Mỗi khách đếm một lần mỗi tháng hoạt động.
- [ ] Tính CohortSize, ActiveCustomers, RetentionRate = ActiveCustomers / CohortSize * 100.
- [ ] Tạo đủ ô CohortMonth–ActivityMonth từ tháng bắt đầu cohort đến tháng 12/2024. Ô đã quan sát nhưng không mua là 0; không tạo tháng tương lai sau 12/2024.

**Đầu ra:** CohortMonth, ActivityMonth, MonthIndex, CohortSize, ActiveCustomers, RetentionRate. Có thể thêm PIVOT theo MonthIndex. MonthIndex 0 phải đạt 100% mỗi cohort.

### Bài 43 — Đối soát tiền bán hàng

- [ ] Trên **toàn bộ lịch sử** đơn đã giao, SUM(LineTotal) theo SalesOrderID thành DetailRevenue.
- [ ] JOIN header; xuất HeaderRevenue = SubTotal, DetailRevenue và Difference = HeaderRevenue - DetailRevenue, giữ độ chính xác trước khi làm tròn.
- [ ] Đếm đơn có ABS(Difference) > 0.01, tìm chênh lệch tuyệt đối lớn nhất và tổng Difference.
- [ ] Kiểm tra TotalDue = SubTotal + TaxAmt + Freight, cũng dùng ngưỡng sai lệch 0.01.
- [ ] Giải thích vì sao SUM(TotalDue) không bằng SUM(LineTotal), và JOIN header/detail rồi SUM(SubTotal) có thể sai.

**Đầu ra:** bảng một dòng mỗi đơn và bảng tổng hợp lỗi. Header có thể dùng money với 4 chữ số thập phân, còn LineTotal có độ chính xác khác; không yêu cầu bằng nhau tuyệt đối đến mọi chữ số.

## 9. Nhóm G — DDL/DML trên bản sao dữ liệu thực tế

Hai bài dùng **local temporary table** `#ProductPractice` trong tempdb, chỉ có hiệu lực ở phiên kết nối hiện tại. Làm cả hai trong cùng cửa sổ SSMS. Các thay đổi chỉ áp dụng cho bảng tạm.

- [ ] **Bài 44 — CREATE, INSERT SELECT và ALTER.** Tạo `#ProductPractice`: ProductID INT PRIMARY KEY; ProductName NVARCHAR(50) NOT NULL; ListPrice DECIMAL(19,4) NOT NULL CHECK (ListPrice >= 0); Color NVARCHAR(15) NULL. INSERT đúng 20 sản phẩm đầu từ Production.Product theo ProductID tăng dần, ánh xạ Name → ProductName, chỉ rõ danh sách cột. ALTER thêm Note NVARCHAR(100) NULL. Kiểm tra đủ 20 dòng và kiểu dữ liệu phù hợp.
- [ ] **Bài 45 — UPDATE, DELETE và ROLLBACK.** Từ bảng tạm bài 44, lưu lại dữ liệu trước thay đổi. BEGIN TRANSACTION; chọn đúng 5 ProductID nhỏ nhất vào tập ID cố định; UPDATE Note = N'Đang thực hành' cho tập đó; DELETE đúng các ID đó; kiểm tra còn 15 dòng bên trong transaction. ROLLBACK; kiểm tra trở lại 20 dòng và Note trở lại giá trị cũ. Giải thích khi nào có thể rollback UPDATE/DELETE và tác dụng của COMMIT.

## 10. Gợi ý — mở sau khi tự thử

<details>
<summary>Nhóm A–B: lọc và tổng hợp</summary>

- Dùng tiền tố `N` cho chuỗi tiếng Việt, ví dụ `N'Chưa có giá bán'`.
- `IS NULL` kiểm tra thiếu dữ liệu; ISNULL/COALESCE thay cách hiển thị.
- Cận trên mở phù hợp cả khi OrderDate có giờ: `OrderDate >= '20240101' AND OrderDate < '20250101'`.
- WHERE lọc đầu vào; HAVING lọc nhóm đã tổng hợp.
- Dùng `DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)` làm MonthStart.
- Tránh chia số nguyên khi tính tỷ lệ bằng decimal hoặc nhân 100.0.
- Không ép dataset phải có các trạng thái chưa xuất hiện.

</details>

<details>
<summary>Nhóm C–D: JOIN và tập hợp</summary>

- Alias p, ps, pc giúp phân biệt ba cột Name của cây danh mục.
- CONCAT với COALESCE/CASE giúp ghép tên khi MiddleName NULL; xử lý khoảng trắng dư.
- Có khách có cả PersonID và StoreID. LEFT JOIN hai bảng, áp dụng thứ tự ưu tiên tên trong đề.
- Muốn giữ khách không mua năm 2024, đặt bộ lọc đơn trong ON hoặc tập con đã lọc. WHERE trên header sau LEFT JOIN có thể loại khách không mua.
- Dùng COUNT(h.SalesOrderID), không dùng COUNT(*) để đếm đơn sau LEFT JOIN. SUM không phát sinh cần COALESCE(..., 0).
- NOT EXISTS tìm bản ghi không có quan hệ thỏa điều kiện. Cẩn thận với NOT IN nếu tập con có NULL.
- UNION loại trùng toàn bộ tập ghép; UNION ALL giữ dòng của cả hai tập.

</details>

<details>
<summary>Nhóm E–G: window function và dự án</summary>

- Tổng hợp trong CTE rồi tính window ở SELECT ngoài; thêm CTE/subquery nếu cần lọc kết quả ROW_NUMBER/DENSE_RANK.
- Bài 33: `PARTITION BY CustomerID ORDER BY OrderDate DESC, SalesOrderID DESC`.
- Bài 36: `100.0 * (Revenue - PreviousRevenue) / NULLIF(PreviousRevenue, 0)`.
- Bài 39: tổng hợp detail theo đơn trước khi JOIN, hoặc tổng hợp hai nguồn theo tháng rồi ghép. Không dùng SUM(DISTINCT SubTotal) để sửa nhân dòng: hai đơn khác nhau có thể cùng tiền.
- Bài 40/42: lấy MIN(OrderDate) trước khi lọc cohort năm 2024.
- Bài 42: tạo 12 tháng bằng VALUES hoặc CTE, ghép cohort với ActivityMonth >= CohortMonth, rồi LEFT JOIN số khách hoạt động.
- Bài 44: không cần IDENTITY vì ProductID sao chép từ dataset. INSERT SELECT dùng TOP (20) kèm ORDER BY ProductID.
- Bài 45: giữ cố định tập 5 ID, tránh chạy lại TOP sau DELETE rồi chọn nhầm nhóm khác. Có thể dùng bảng tạm thứ hai cho tập ID.
- SQL Server rollback được thay đổi chưa commit trong transaction, không phụ thuộc việc chạy trên cloud.

</details>

## 11. Mốc kết quả đã kiểm tra trên dataset của bạn

Mốc dưới đây dùng database nguyên trạng từ file `.bak`. **Dấu phẩy ngăn hàng nghìn; dấu chấm ngăn phần thập phân** trong các bảng kết quả.

<details>
<summary>Số dòng và các bài cơ bản</summary>

| Bài / chỉ tiêu | Kết quả mong đợi |
|---|---|
| Bài 02 | 504 sản phẩm |
| Bài 03 | 61 sản phẩm |
| Bài 05 | 248 sản phẩm Color NULL |
| Bài 06 | 14,244 đơn |
| Bài 07 | ProductID 749, 750, 751, 752, 753; cùng ListPrice = 3,578.27 |
| Bài 09 | Giá thấp nhất 0; cao nhất 3,578.27; 200 sản phẩm giá 0 |
| Bài 10 | COUNT(*) = 504; COUNT(Color) = 256; COUNT(ProductSubcategoryID) = 295 |
| Bài 11 | Một nhóm: Status = 5, số đơn = 31,465 |
| Bài 16 | 14,244 dòng, không trùng SalesOrderID |
| Bài 17 | 19,820 dòng, không trùng CustomerID |
| Bài 17, dữ liệu phụ | 701 Customer thiếu PersonID; 1,336 có StoreID; 635 có cả hai ID |
| Bài 18 | 56,721 dòng detail; SUM(OrderQty) = 131,936; 238 ProductID khác nhau |
| Bài 19 | 504 dòng; 209 sản phẩm thiếu ProductSubcategoryID |
| Bài 20 | 19,820 dòng; tổng số đơn = 14,244 |
| Bài 21 | 701 khách chưa từng có đơn |
| Bài 22 | 238 sản phẩm chưa bán trên toàn bộ lịch sử |
| Bài 24 / 38 | 10 vùng |
| Bài 31 | Tập A: 3,155 khách; tập B: 11,145; UNION ALL: 14,300 dòng |
| Bài 33 / 41 | 19,119 khách từng có đơn đã giao trên toàn bộ lịch sử |
| Bài 35 | Lũy kế cuối tháng 12/2024 = 43,671,889.50 sau làm tròn |
| Bài 42 | 12 cohort; 78 dòng khi bổ sung đủ tháng quan sát |
| Bài 43 | 31,465 đơn đối soát; 0 đơn có ABS(Difference) > 0.01 |
| Bài 43 | Chênh lệch tuyệt đối lớn nhất 0.000050; tổng Difference 0.004012 |
| Bài 44 / 45 | 20 dòng ban đầu; 15 sau DELETE trong transaction; 20 sau ROLLBACK |

</details>

<details>
<summary>Báo cáo năm — bài 12</summary>

| Năm | Đơn đã giao | Khách mua khác nhau | Doanh thu SubTotal | Tổng TotalDue |
|---|---:|---:|---:|---:|
| 2022 | 1,692 | 1,412 | 14,561,051.59 | 16,316,694.17 |
| 2023 | 3,830 | 3,155 | 31,604,921.95 | 35,514,705.67 |
| 2024 | 14,244 | 11,145 | 43,671,889.50 | 49,020,486.51 |
| 2025 | 11,699 | 10,303 | 20,008,518.36 | 22,364,899.77 |

Năm 2022 và 2025 chỉ có một phần năm. Không coi chênh lệch tổng doanh thu của hai năm có độ phủ khác nhau là tăng trưởng cả năm tương đương.

</details>

<details>
<summary>12 tháng năm 2024 — bài 13, 35 và 39</summary>

| Tháng | Đơn đã giao | Khách mua khác nhau | Doanh thu SubTotal |
|---|---:|---:|---:|
| 2024-01 | 400 | 400 | 2,087,872.46 |
| 2024-02 | 338 | 338 | 2,343,260.23 |
| 2024-03 | 443 | 443 | 3,407,037.41 |
| 2024-04 | 426 | 426 | 2,533,057.41 |
| 2024-05 | 436 | 433 | 3,258,341.13 |
| 2024-06 | 741 | 735 | 5,063,798.38 |
| 2024-07 | 1,755 | 1,694 | 4,918,580.19 |
| 2024-08 | 1,785 | 1,723 | 3,325,296.10 |
| 2024-09 | 1,796 | 1,744 | 4,539,829.00 |
| 2024-10 | 1,971 | 1,902 | 4,820,725.33 |
| 2024-11 | 2,100 | 2,036 | 3,291,238.29 |
| 2024-12 | 2,053 | 1,975 | 4,082,853.58 |

Tổng đơn = **14,244**. Doanh thu từ số chưa làm tròn = **43,671,889.50** sau làm tròn. Khách khác nhau cả năm = **11,145**, không bằng tổng khách từng tháng. Cộng tiền tháng đã làm tròn có thể lệch vài xu so với tổng năm rồi mới làm tròn.

</details>

<details>
<summary>Doanh thu danh mục năm 2024 — bài 23</summary>

| ProductCategoryID | Danh mục | SUM(LineTotal), làm tròn 2 số |
|---|---|---:|
| 1 | Bikes | 36,313,572.48 |
| 2 | Components | 5,612,935.34 |
| 3 | Clothing | 1,068,708.93 |
| 4 | Accessories | 676,672.75 |

Đây là tiền từ detail. Khi so tổng với SubTotal, giữ độ chính xác để đối soát trước khi làm tròn.

</details>

<details>
<summary>Quy mô cohort và khách mới — bài 40 và 42</summary>

| Tháng mua đầu tiên | CohortSize / Khách mới |
|---|---:|
| 2024-01 | 295 |
| 2024-02 | 265 |
| 2024-03 | 310 |
| 2024-04 | 326 |
| 2024-05 | 346 |
| 2024-06 | 334 |
| 2024-07 | 1,289 |
| 2024-08 | 1,163 |
| 2024-09 | 1,091 |
| 2024-10 | 1,136 |
| 2024-11 | 1,158 |
| 2024-12 | 1,054 |

Bài 40: lấy khách mua trong bảng báo cáo tháng trừ khách mới để kiểm tra khách quay lại. Tháng 01/2024: **400 = 295 mới + 105 quay lại**.

Bài 42: cohort tháng 01 có 12 tháng quan sát, tháng 02 có 11… tháng 12 có 1; tổng **78 ô**. Đây là số dòng sau bổ sung ô 0, không phải số cohort.

</details>

## 12. Tự đánh giá lời giải

- [ ] Đúng database, schema, cột và khoảng ngày.
- [ ] Đếm đúng đơn, dòng hàng và khách khác nhau; không nhầm cấp dữ liệu.
- [ ] Giữ khách/sản phẩm không phát sinh khi đề yêu cầu.
- [ ] Chọn đúng SubTotal, TotalDue hoặc LineTotal theo ý nghĩa chỉ tiêu.
- [ ] Không nhân tiền header do JOIN detail; không dùng SUM(DISTINCT SubTotal) để che lỗi.
- [ ] Xử lý NULL, chia cho 0, đồng hạng và thứ tự kết quả.
- [ ] Tìm khách mới từ toàn bộ lịch sử trước khi lọc kỳ báo cáo.
- [ ] Kết quả khớp mốc kiểm tra và giải thích được cách truy vấn hoạt động.

**Tự nâng độ khó:** viết lại một bài bằng hai cách (JOIN/EXISTS, subquery/CTE, PIVOT/SUM CASE), rồi so sánh tập kết quả. Chỉ so tốc độ khi hai cách đã đúng cùng ý nghĩa.
