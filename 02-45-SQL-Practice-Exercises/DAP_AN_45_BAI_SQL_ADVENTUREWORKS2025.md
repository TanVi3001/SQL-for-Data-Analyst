# 45 bài SQL AdventureWorks2025 — đề bài, đáp án và giải thích từng dòng

Tài liệu giải đúng 45 bài trong `BAI_TAP_THUC_HANH_SQL.md`. Mỗi bài chép lại đầy đủ đề từ file gốc, có hướng giải, giải thích các bước, SQL với chú thích trên từng dòng và cách kiểm tra. Những bài JOIN/FULL JOIN bạn trao đổi riêng trong chat có cách đánh số khác; số bài ở đây theo **file đề 45 bài**.

## Cách sử dụng

Chạy `USE AdventureWorks2025;` trong SSMS trước khi làm. Có thể chạy riêng từng khối SQL; bài 44–45 cần cùng cửa sổ kết nối. File `.sql` đi kèm chứa đề bài và cùng các lời giải để chạy trực tiếp; các dấu `GO` ngăn cách batch, không đóng kết nối.

Các báo cáo mặc định dùng **đơn Status = 5 trong năm 2024**, trừ bài ghi toàn bộ lịch sử. Doanh thu header dùng SubTotal, theo sản phẩm dùng LineTotal. TotalDue gồm thêm thuế và vận chuyển. Các kết quả tiền chỉ được làm tròn ở SELECT cuối.

### Cách đọc các từ khóa

| Thành phần | Vai trò |
|---|---|
| FROM / JOIN / ON | Xác định nguồn và quan hệ nối |
| WHERE | Lọc từng dòng trước tổng hợp |
| GROUP BY | Gom dòng thành nhóm |
| HAVING | Lọc các nhóm sau tổng hợp |
| SELECT | Chọn cột, biểu thức và tên cột đầu ra |
| ORDER BY | Sắp xếp kết quả |
| CTE: `;WITH ... AS (...)` | Đặt tên cho kết quả trung gian trong một câu lệnh |
| `OVER (PARTITION BY ... ORDER BY ...)` | Tính trên tập dòng liên quan mà vẫn giữ từng dòng |

Đây là thứ tự tư duy về ý nghĩa truy vấn, không phải cam kết về thứ tự thực thi vật lý của SQL Server. Alias như p, h, d chỉ là tên ngắn của nguồn dữ liệu, không tạo bản sao bảng.

## Mục lục 45 bài

| Nhóm | Đi đến bài |
|---|---|
| A — SELECT và lọc | [01](#bai-01) · [02](#bai-02) · [03](#bai-03) · [04](#bai-04) · [05](#bai-05) · [06](#bai-06) · [07](#bai-07) · [08](#bai-08) |
| B — Tổng hợp | [09](#bai-09) · [10](#bai-10) · [11](#bai-11) · [12](#bai-12) · [13](#bai-13) · [14](#bai-14) · [15](#bai-15) |
| C — JOIN | [16](#bai-16) · [17](#bai-17) · [18](#bai-18) · [19](#bai-19) · [20](#bai-20) · [21](#bai-21) · [22](#bai-22) · [23](#bai-23) · [24](#bai-24) |
| D — Subquery | [25](#bai-25) · [26](#bai-26) · [27](#bai-27) · [28](#bai-28) · [29](#bai-29) · [30](#bai-30) · [31](#bai-31) |
| E — Window function | [32](#bai-32) · [33](#bai-33) · [34](#bai-34) · [35](#bai-35) · [36](#bai-36) · [37](#bai-37) · [38](#bai-38) |
| F — Phân tích | [39](#bai-39) · [40](#bai-40) · [41](#bai-41) · [42](#bai-42) · [43](#bai-43) |
| G — DDL/DML | [44](#bai-44) · [45](#bai-45) |

Mỗi dòng SQL có ghi chú `--` giải thích ngay bên phải. Đọc phần đề và hướng giải trước, sau đó lần lượt đọc code từ nguồn dữ liệu, điều kiện, tổng hợp đến cột đầu ra. Chỉ copy nội dung bên trong khối `sql` vào SSMS.

## Nhóm A — SELECT, WHERE, NULL và sắp xếp

<a id="bai-01"></a>

### Bài 01 — Khám phá dữ liệu

**Đề bài:**

Xem 10 dòng đầu của Product, SalesOrderHeader và SalesOrderDetail. Chọn cột nghiệp vụ, sắp xếp theo khóa chính; không lấy XML hoặc rowguid. Xác định bảng nào có một dòng mỗi đơn và bảng nào có nhiều dòng mỗi đơn.

**Cách hiểu:** Product có một dòng mỗi sản phẩm; header một dòng mỗi đơn; detail một dòng mỗi mục trong đơn. TOP chỉ ổn định khi có ORDER BY xác định; detail có khóa gồm hai cột.

**Giải thích các bước:**

- Chạy ba SELECT độc lập sẽ nhận ba bảng kết quả; TOP (10) áp dụng riêng cho từng SELECT.
- ProductID định danh sản phẩm, SalesOrderID định danh đơn. Một SalesOrderID có nhiều SalesOrderDetailID nên bảng detail có cấp độ chi tiết khác header.
- ORDER BY đầy đủ khóa xác định đúng 10 dòng nào được lấy; thứ tự nhìn thấy khi không ORDER BY không phải một bảo đảm.

```sql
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
```

**Kiểm tra:** có ba bảng kết quả, mỗi bảng 10 dòng. Một SalesOrderID có thể lặp trong bảng detail; đó không phải trùng đơn sai dữ liệu.

<a id="bai-02"></a>

### Bài 02 — Chọn cột và bí danh

**Đề bài:**

Lấy ProductID, Name, ProductNumber, ListPrice từ Product. Đặt bí danh Name thành ProductName và ListPrice thành GiaNiemYet.

**Cách hiểu:** AS chỉ đổi nhãn cột trong kết quả, không đổi tên cột gốc hoặc giá trị.

**Giải thích các bước:**

- FROM xác định bảng nguồn; SELECT chọn đúng bốn cột cần hiển thị.
- AS ProductName và AS GiaNiemYet chỉ đặt nhãn cho kết quả. Bảng Product vẫn giữ tên cột Name và ListPrice.
- Không có WHERE nên cả sản phẩm giá 0 hoặc thiếu màu đều được giữ.

```sql
SELECT -- Bắt đầu danh sách cột cần xem.
    p.ProductID, -- Lấy mã sản phẩm.
    p.Name AS ProductName, -- Hiển thị cột Name dưới tên ProductName.
    p.ProductNumber, -- Lấy mã hàng dùng trong nghiệp vụ.
    p.ListPrice AS GiaNiemYet -- Đặt tên dễ đọc cho giá niêm yết.
FROM Production.Product AS p -- Nguồn là bảng sản phẩm.
ORDER BY p.ProductID; -- Sắp xếp mã tăng dần để dễ đối chiếu.
```

**Kiểm tra:** 504 dòng, gồm 4 cột yêu cầu.

<a id="bai-03"></a>

### Bài 03 — Kết hợp điều kiện

**Đề bài:**

Lấy sản phẩm có ListPrice từ 100 đến 1.000, gồm hai đầu mút, và Color là Black hoặc Red. Sắp xếp giá giảm dần, ProductID tăng dần khi bằng giá.

**Cách hiểu:** BETWEEN bao gồm cả 100 và 1000; IN tương đương điều kiện màu Black hoặc Red. AND yêu cầu đồng thời thỏa điều kiện giá và màu.

**Giải thích các bước:**

- BETWEEN 100 AND 1000 tương đương >= 100 AND <= 1000.
- IN kiểm tra màu thuộc tập Black/Red. AND buộc điều kiện giá và màu cùng đúng.
- Ví dụ sản phẩm Red giá 1500 bị loại. Nếu viết OR, hãy nhóm điều kiện màu bằng ngoặc để tránh cho dòng đó lọt qua.

```sql
SELECT p.ProductID, p.Name, p.ListPrice, p.Color -- Hiển thị thông tin để kiểm tra điều kiện.
FROM Production.Product AS p -- Đọc sản phẩm.
WHERE p.ListPrice BETWEEN 100 AND 1000 -- Giữ giá từ 100 đến 1000, gồm hai đầu mút.
  AND p.Color IN (N'Black', N'Red') -- Chỉ giữ một trong hai màu này.
ORDER BY p.ListPrice DESC, p.ProductID ASC; -- Giá cao trước; bằng giá thì mã nhỏ trước.
```

**Kiểm tra:** 61 sản phẩm. Nếu viết bằng OR, cần ngoặc để không làm sai phạm vi điều kiện giá.

<a id="bai-04"></a>

### Bài 04 — LIKE

**Đề bài:**

Tìm sản phẩm có tên bắt đầu bằng `Mountain-`. Viết truy vấn khác tìm sản phẩm có tên chứa `Helmet`. Trả ProductID, Name, ListPrice.

**Cách hiểu:** `%` khớp với một chuỗi dài bất kỳ, kể cả chuỗi rỗng. Vị trí của `%` quyết định tìm tiền tố hay chuỗi xuất hiện ở bất cứ đâu.

**Giải thích các bước:**

- Mountain-% giữ phần tiền tố Mountain- và cho phép bất kỳ phần đuôi nào.
- %Helmet% cho phép cả phần trước và sau Helmet, nên từ đó có thể nằm giữa tên.
- Hai truy vấn tìm theo hai mẫu độc lập; không ghép hai điều kiện bằng AND vì đề yêu cầu hai danh sách riêng.

```sql
SELECT p.ProductID, p.Name, p.ListPrice -- Chọn thông tin sản phẩm.
FROM Production.Product AS p -- Đọc danh sách sản phẩm.
WHERE p.Name LIKE N'Mountain-%' -- Tên bắt đầu chính xác bằng Mountain-.
ORDER BY p.ProductID; -- Sắp xếp để kết quả dễ xem.

SELECT p.ProductID, p.Name, p.ListPrice -- Chọn cùng cấu trúc cột cho truy vấn thứ hai.
FROM Production.Product AS p -- Đọc lại bảng sản phẩm.
WHERE p.Name LIKE N'%Helmet%' -- Tên chứa Helmet ở bất kỳ vị trí nào.
ORDER BY p.ProductID; -- Sắp xếp theo mã.
```

**Lưu ý:** việc phân biệt chữ hoa/thường phụ thuộc collation của cột/database.

**Kiểm tra trên dataset:** truy vấn Mountain- có 32 dòng; truy vấn Helmet có 3 dòng.

<a id="bai-05"></a>

### Bài 05 — NULL

**Đề bài:**

Tìm sản phẩm chưa có Color. Viết phiên bản hiển thị Color là `Unknown` khi NULL, không sửa dữ liệu. Giải thích vì sao `Color = NULL` không trả kết quả mong muốn.

**Cách hiểu:** NULL diễn tả thiếu/chưa biết giá trị. So sánh `= NULL` cho kết quả UNKNOWN, nên không được WHERE giữ lại. COALESCE thay cách hiển thị, không UPDATE bảng.

**Giải thích các bước:**

- WHERE Color IS NULL chọn đúng các dòng thiếu màu, không chọn chuỗi rỗng hoặc chuỗi văn bản NULL.
- Trong phiên bản thứ hai, điều kiện WHERE vẫn kiểm tra dữ liệu gốc. COALESCE chỉ thay giá trị được đưa ra ở SELECT.
- Nếu bỏ WHERE, bạn sẽ thấy đủ 504 sản phẩm và chỉ những màu thiếu mới được hiển thị Unknown.

```sql
SELECT p.ProductID, p.Name, p.Color -- Hiển thị màu gốc, có thể là NULL.
FROM Production.Product AS p -- Đọc bảng sản phẩm.
WHERE p.Color IS NULL -- Kiểm tra thiếu màu bằng IS NULL.
ORDER BY p.ProductID; -- Sắp xếp mã tăng dần.

SELECT p.ProductID, p.Name, COALESCE(p.Color, N'Unknown') AS DisplayColor -- Thay NULL bằng Unknown trong kết quả.
FROM Production.Product AS p -- Nguồn dữ liệu vẫn không thay đổi.
WHERE p.Color IS NULL -- Vẫn chỉ lấy sản phẩm thiếu màu.
ORDER BY p.ProductID; -- Giữ thứ tự giống truy vấn đầu.
```

**Kiểm tra:** cả hai truy vấn có 248 dòng.

<a id="bai-06"></a>

### Bài 06 — Lọc ngày

**Đề bài:**

Lấy đơn đã giao năm 2024: SalesOrderID, OrderDate, CustomerID, SubTotal, TotalDue. Dùng khoảng ngày có cận trên mở, không dùng YEAR trong WHERE.

**Cách hiểu:** cận trên `< 2025-01-01` bao phủ toàn bộ ngày 31/12/2024, kể cả có giờ. Tránh bọc OrderDate trong YEAR ở WHERE để điều kiện có thể tận dụng chỉ mục phù hợp.

**Giải thích các bước:**

- Ngày 01/01/2024 được lấy vì dùng >=; ngày 01/01/2025 bị loại vì dùng <.
- Status = 5 và khoảng ngày nối bằng AND, nên một đơn phải thỏa cả hai điều kiện.
- OrderDate có kiểu datetime; cận trên mở lấy cả thời điểm tối ngày 31/12. BETWEEN với cận cuối là 2024-12-31 chỉ bao gồm đến đầu ngày đó.

```sql
SELECT h.SalesOrderID, h.OrderDate, h.CustomerID, h.SubTotal, h.TotalDue -- Chọn cột đề yêu cầu.
FROM Sales.SalesOrderHeader AS h -- Mỗi dòng là một đơn.
WHERE h.Status = 5 -- Chỉ lấy đơn đã giao.
  AND h.OrderDate >= '20240101' -- Bao gồm đầu năm 2024.
  AND h.OrderDate < '20250101' -- Loại đầu năm 2025 trở đi.
ORDER BY h.OrderDate, h.SalesOrderID; -- Sắp theo ngày rồi mã đơn để phá hòa.
```

**Kiểm tra:** 14.244 dòng. Điều kiện có thể dùng chỉ mục không có nghĩa optimizer chắc chắn chọn index seek.

<a id="bai-07"></a>

### Bài 07 — TOP và đồng giá

**Đề bài:**

Lấy đúng 5 sản phẩm có ListPrice cao nhất, phá hòa bằng ProductID tăng dần. Viết truy vấn khác lấy danh sách Color không trùng và không NULL.

**Cách hiểu:** TOP (5) trả đúng 5 dòng; thêm ProductID để chọn ổn định khi nhiều sản phẩm đồng giá. DISTINCT loại màu lặp trong kết quả.

**Giải thích các bước:**

- ORDER BY ListPrice DESC đưa giá cao lên đầu; ProductID ASC quyết định thứ tự khi bằng giá.
- TOP (5) chọn năm dòng đầu sau thứ tự này. WITH TIES có thể trả hơn năm dòng nên không phù hợp yêu cầu đúng năm.
- DISTINCT áp dụng trên cột Color được SELECT, còn WHERE loại NULL trước khi danh sách màu được hình thành.

```sql
SELECT TOP (5) p.ProductID, p.Name, p.ListPrice -- Chọn đúng 5 sản phẩm.
FROM Production.Product AS p -- Đọc bảng sản phẩm.
ORDER BY p.ListPrice DESC, p.ProductID ASC; -- Giá cao trước, bằng giá chọn mã nhỏ trước.

SELECT DISTINCT p.Color -- Mỗi màu chỉ xuất hiện một lần.
FROM Production.Product AS p -- Đọc màu từ sản phẩm.
WHERE p.Color IS NOT NULL -- Loại giá trị màu chưa biết.
ORDER BY p.Color; -- Sắp danh sách màu theo collation.
```

**Kiểm tra:** TOP 5 có ProductID 749–753, đều có giá 3578.27. Không dùng WITH TIES vì đề yêu cầu đúng 5 dòng.

Danh sách màu không NULL có 9 giá trị khác nhau.

<a id="bai-08"></a>

### Bài 08 — CASE

**Đề bài:**

Gắn nhãn theo thứ tự: ListPrice = 0 là `Chưa có giá bán`; trên 0 và dưới 500 là `Dưới 500`; từ 500 đến dưới 2.000 là `500 đến dưới 2000`; còn lại là `Từ 2000`. Xuất ProductID, Name, ListPrice và nhãn.

**Cách hiểu:** CASE chọn nhánh đúng đầu tiên. Khi đã loại giá 0 ở nhánh đầu, nhánh dưới 500 chỉ còn giá dương trong dataset này; các cận 500 và 2000 được đưa vào đúng nhóm.

**Giải thích các bước:**

- CASE xét từ trên xuống và trả nhánh đầu tiên đúng. Giá 0 được nhận diện trước nhóm dưới 500.
- Giá 499 vào nhóm dưới 500; giá 500 vào nhóm tiếp theo; giá 2000 vào ELSE.
- CASE tạo cột phân loại trên từng dòng, không gom sản phẩm và không thay đổi ListPrice gốc.

```sql
SELECT p.ProductID, p.Name, p.ListPrice, -- Hiển thị sản phẩm và giá gốc.
    CASE -- Bắt đầu phân loại theo thứ tự các điều kiện.
        WHEN p.ListPrice = 0 THEN N'Chưa có giá bán' -- Tách giá 0 trước.
        WHEN p.ListPrice > 0 AND p.ListPrice < 500 THEN N'Dưới 500' -- Nhóm giá dương dưới 500.
        WHEN p.ListPrice >= 500 AND p.ListPrice < 2000 THEN N'500 đến dưới 2000' -- Bao gồm 500, loại 2000.
        ELSE N'Từ 2000' -- Các giá còn lại của dữ liệu này thuộc nhóm cao nhất.
    END AS PriceGroup -- Kết thúc CASE và đặt tên cột mới.
FROM Production.Product AS p -- Đọc bảng sản phẩm.
ORDER BY p.ProductID; -- Giữ thứ tự mã dễ tra cứu.
```

**Kiểm tra:** 504 sản phẩm, trong đó 200 sản phẩm mang nhãn Chưa có giá bán.

## Nhóm B — Aggregate, GROUP BY và HAVING

<a id="bai-09"></a>

### Bài 09 — Tổng quan giá

**Đề bài:**

Trả một dòng gồm số sản phẩm, giá thấp nhất, cao nhất, giá trung bình và SUM(StandardCost). Viết thêm phiên bản chỉ tính sản phẩm ListPrice > 0. Giải thích vì sao SUM(StandardCost) này không phải tổng giá trị tồn kho.

**Cách hiểu:** không có GROUP BY nên toàn bộ tập sau WHERE tạo một nhóm tổng hợp. Chuyển money sang decimal trước AVG để giữ thêm độ chính xác khi tính trung bình.

**Giải thích các bước:**

- Mỗi hàm tổng hợp xử lý toàn bộ các dòng sau WHERE; vì không GROUP BY, mỗi SELECT chỉ trả một dòng.
- AVG bỏ NULL, không tự bỏ 0. Muốn trung bình giá bán dương phải lọc ListPrice > 0 như phiên bản thứ hai.
- StandardCost là chi phí đơn vị của từng mã. Giá trị tồn kho cần thêm lượng tồn; chỉ cộng StandardCost chưa tính số đơn vị đang có.

```sql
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
```

**Kiểm tra:** số sản phẩm lần lượt 504 và 304; min toàn bộ = 0, max = 3578.27. Tổng StandardCost chỉ cộng chi phí của một đơn vị mỗi mã hàng; muốn định giá tồn kho phải có số lượng tồn thực tế và quy tắc giá vốn phù hợp.

<a id="bai-10"></a>

### Bài 10 — COUNT và NULL

**Đề bài:**

So sánh COUNT(*), COUNT(Color), COUNT(ProductSubcategoryID) và COUNT(DISTINCT Color) trên Product. Giải thích sự khác nhau.

**Cách hiểu:** COUNT(*) đếm dòng; COUNT(cột) chỉ đếm dòng có cột không NULL; COUNT(DISTINCT cột) đếm giá trị khác nhau và cũng bỏ NULL.

**Giải thích các bước:**

- COUNT(*) không quan tâm giá trị từng cột, nên đếm đủ 504 dòng.
- COUNT(Color) bỏ 248 dòng NULL nên còn 256. COUNT(ProductSubcategoryID) bỏ 209 dòng NULL nên còn 295.
- COUNT(DISTINCT Color) bỏ NULL và gộp các màu lặp lại; một màu xuất hiện ở nhiều sản phẩm vẫn chỉ tính một.

```sql
SELECT COUNT(*) AS AllProducts, -- Đếm mọi dòng sản phẩm.
    COUNT(p.Color) AS ProductsWithColor, -- Chỉ đếm sản phẩm có màu.
    COUNT(p.ProductSubcategoryID) AS ProductsWithSubcategory, -- Chỉ đếm sản phẩm được gán danh mục con.
    COUNT(DISTINCT p.Color) AS DistinctColors -- Đếm số màu khác nhau, bỏ NULL.
FROM Production.Product AS p; -- Tổng hợp toàn bộ bảng.
```

**Kiểm tra:** ba chỉ tiêu đầu là 504, 256, 295. Không dùng COUNT(Color) để suy ra tổng sản phẩm nếu Color có thể NULL.

<a id="bai-11"></a>

### Bài 11 — Trạng thái đơn

**Đề bài:**

Trên toàn bộ lịch sử, đếm đơn theo Status và thêm mô tả bằng CASE: 1 In process; 2 Approved; 3 Backordered; 4 Rejected; 5 Shipped; 6 Cancelled. Giải thích vì sao kết quả hiện tại không có đủ 6 dòng.

**Cách hiểu:** GROUP BY chỉ tạo nhóm cho trạng thái thật sự xuất hiện. CASE không tự tạo thêm dòng cho trạng thái chưa có dữ liệu.

**Giải thích các bước:**

- GROUP BY Status tạo một nhóm cho mỗi mã trạng thái thật sự có trong bảng.
- CASE diễn giải mã số thành chữ trong dòng kết quả; các nhánh CASE không tạo thêm nhóm không có dữ liệu.
- Không lọc năm vì đề hỏi toàn bộ lịch sử. Dataset có một trạng thái không làm câu GROUP BY sai.

```sql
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
```

**Kiểm tra:** một dòng Status 5, OrderCount = 31.465.

<a id="bai-12"></a>

### Bài 12 — Báo cáo năm

**Đề bài:**

Với đơn đã giao trên toàn bộ lịch sử, tính từng năm: số đơn, số khách mua khác nhau, SUM(SubTotal), SUM(TotalDue). Sắp xếp năm tăng dần.

**Cách hiểu:** một khách mua nhiều đơn trong năm chỉ được COUNT DISTINCT một lần trong năm đó. Khách có thể xuất hiện trong nhiều năm, nên không cộng khách từng năm thành khách khác nhau toàn kỳ.

**Giải thích các bước:**

- WHERE chọn đơn đã giao, GROUP BY YEAR(OrderDate) chia chúng thành các năm.
- COUNT(*) đếm đơn; COUNT(DISTINCT CustomerID) đếm khách, nên khách mua 10 đơn cùng năm chỉ đóng góp 1 vào cột khách.
- Revenue cộng SubTotal; TotalDue cộng cả thuế và vận chuyển. Cần giữ hai cột riêng để đọc đúng ý nghĩa.

```sql
SELECT YEAR(h.OrderDate) AS OrderYear, -- Chuyển ngày đặt thành khóa nhóm năm.
    COUNT(*) AS OrderCount, -- Đếm đơn của năm.
    COUNT(DISTINCT h.CustomerID) AS PurchasingCustomers, -- Đếm khách khác nhau trong năm.
    CAST(SUM(h.SubTotal) AS decimal(20,2)) AS Revenue, -- Tổng tiền hàng, làm tròn đầu ra.
    CAST(SUM(h.TotalDue) AS decimal(20,2)) AS TotalDue -- Tổng tiền phải trả gồm thuế/phí.
FROM Sales.SalesOrderHeader AS h -- Đọc nguồn cấp đơn để không nhân tiền.
WHERE h.Status = 5 -- Chỉ tính đơn đã giao, xét toàn bộ lịch sử.
GROUP BY YEAR(h.OrderDate) -- Gom theo năm.
ORDER BY OrderYear; -- Hiển thị đúng trình tự thời gian.
```

**Kiểm tra:** 4 dòng năm 2022–2025. Năm 2024 có 14.244 đơn, 11.145 khách, Revenue = 43,671,889.50. Năm đầu và cuối không đủ 12 tháng.

<a id="bai-13"></a>

### Bài 13 — Doanh thu tháng

**Đề bài:**

Năm 2024, tính từng tháng: số đơn, số khách mua khác nhau và doanh thu SubTotal. Dùng ngày đầu tháng làm khóa nhóm, thay vì chỉ dùng số tháng.

**Cách hiểu:** ngày đầu tháng chứa cả năm và tháng, nên vẫn đúng nếu sau này mở rộng ra nhiều năm. Dataset hiện có đủ 12 tháng năm 2024.

**Giải thích các bước:**

- DATEFROMPARTS đưa mọi ngày trong cùng tháng về một khóa, ví dụ 2024-06-01.
- GROUP BY khóa đó tạo một dòng mỗi tháng. Cùng một khách mua nhiều đơn chỉ tăng số đơn, không tăng số khách khác nhau quá một trong tháng.
- Năm 2024 của dataset đã có đủ 12 tháng. Bài 39 bổ sung cách dùng lịch tháng để vẫn đủ dòng nếu một tháng không có giao dịch.

```sql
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
```

**Kiểm tra:** 12 dòng; tháng 01 có 400 đơn, Revenue = 2,087,872.46. Tổng tiền tháng chưa làm tròn phải khớp tổng năm.

<a id="bai-14"></a>

### Bài 14 — HAVING

**Đề bài:**

Tìm khách có doanh thu SubTotal năm 2024 từ 100.000 trở lên. Trả CustomerID, số đơn, doanh thu; sắp xếp doanh thu giảm dần, CustomerID tăng dần. Giải thích phần nào thuộc WHERE và phần nào thuộc HAVING.

**Cách hiểu:** WHERE chọn đơn năm 2024 trước; GROUP BY cộng các đơn của từng khách; HAVING loại nhóm doanh thu dưới ngưỡng. Không thể đặt SUM(SubTotal) trực tiếp vào WHERE cùng cấp.

**Giải thích các bước:**

- WHERE loại đơn sai năm/trạng thái trước khi tính tiền khách.
- GROUP BY CustomerID gộp các đơn của một khách; HAVING SUM(SubTotal) >= 100000 giữ cả khách có tổng đúng 100000.
- HAVING so trên tổng gốc. CAST ở SELECT chỉ phục vụ hiển thị nên không thay đổi quyết định giữ hoặc loại khách.

```sql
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
```

**Lưu ý:** điều kiện so sánh dùng tổng chưa làm tròn, tránh đưa nhầm nhóm qua ngưỡng do làm tròn tiền.

**Kiểm tra:** 139 khách thỏa ngưỡng doanh thu của bài.

<a id="bai-15"></a>

### Bài 15 — Tổng hợp có điều kiện

**Đề bài:**

Năm 2024, chia theo OnlineOrderFlag: 1 Online, 0 Offline. Tính số đơn, doanh thu và AOV = SUM(SubTotal) / số đơn mỗi nhóm. Viết thêm truy vấn một dòng với OnlineRevenue và OfflineRevenue bằng SUM(CASE...).

**Cách hiểu:** truy vấn đầu tạo hai dòng theo kênh; truy vấn thứ hai đặt hai kênh thành hai cột. AOV lấy tổng tiền chia số đơn, không lấy trung bình giá của dòng hàng.

**Giải thích các bước:**

- Ở truy vấn đầu, mỗi giá trị OnlineOrderFlag tạo một nhóm. CASE đổi mã 0/1 thành nhãn.
- AVG(SubTotal) đúng bằng SUM(SubTotal)/COUNT(*) ở tập này vì SubTotal không NULL và mỗi dòng nguồn là một đơn.
- SUM(CASE...) ở truy vấn thứ hai đưa tiền của kênh phù hợp vào tổng và đưa 0 cho kênh còn lại. Không cần GROUP BY vì muốn một dòng chứa hai tổng.

```sql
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
```

**Kiểm tra:** cộng doanh thu hai kênh trước làm tròn phải bằng doanh thu năm 2024.

## Nhóm C — JOIN và bản ghi chưa có quan hệ

<a id="bai-16"></a>

### Bài 16 — Đơn, khách và vùng

**Đề bài:**

Lấy mọi đơn đã giao năm 2024 kèm SalesOrderID, OrderDate, CustomerID, AccountNumber của Customer, TerritoryName, SubTotal. Giữ đơn nếu thiếu vùng; kết quả vẫn một dòng mỗi đơn.

**Cách hiểu:** bắt đầu từ đơn vì cần giữ mọi đơn đủ điều kiện. Customer nối bằng CustomerID; vùng nối bằng TerritoryID trên chính đơn. Khóa của hai bảng tra cứu đảm bảo không nhân số dòng đơn.

**Giải thích các bước:**

- Header là nguồn chính nên một dòng kết quả đại diện một đơn.
- Customer và Territory là bảng tra cứu theo khóa duy nhất. Mỗi JOIN tìm tối đa một bản ghi nên số dòng đơn được giữ nguyên.
- WHERE chỉ dùng cột header; vì vậy LEFT JOIN Territory vẫn giữ đơn thiếu vùng. Lọc TerritoryName ở WHERE có thể làm mất những đơn đó.

```sql
SELECT h.SalesOrderID, h.OrderDate, h.CustomerID, -- Giữ thông tin nhận diện đơn.
    c.AccountNumber, t.Name AS TerritoryName, h.SubTotal -- Thêm tài khoản khách và tên vùng.
FROM Sales.SalesOrderHeader AS h -- Bảng bên trái là danh sách đơn cần giữ.
LEFT JOIN Sales.Customer AS c ON c.CustomerID = h.CustomerID -- Tìm khách, vẫn giữ đơn nếu không khớp.
LEFT JOIN Sales.SalesTerritory AS t ON t.TerritoryID = h.TerritoryID -- Tìm vùng của đơn, không dùng vùng trên Customer.
WHERE h.Status = 5 -- Giữ đơn đã giao.
  AND h.OrderDate >= '20240101' AND h.OrderDate < '20250101' -- Chỉ lấy năm 2024.
ORDER BY h.SalesOrderID; -- Xem theo mã đơn.
```

**Kiểm tra:** 14.244 dòng, không trùng SalesOrderID. TerritoryName có thể NULL nếu đơn không có vùng khớp.

<a id="bai-17"></a>

### Bài 17 — Tên khách hàng

**Đề bài:**

Hiển thị đủ Customer với CustomerID, AccountNumber, PersonID, StoreID, CustomerName. Nếu có StoreID thì dùng Store.Name; nếu không thì ghép FirstName, MiddleName, LastName, xử lý MiddleName NULL; nếu không có tên thì dùng `Unknown`. Dùng LEFT JOIN và kiểm tra không tăng số dòng.

**Cách hiểu:** Customer không có FirstName/LastName. Customer.PersonID nối Person.BusinessEntityID; Customer.StoreID nối Store.BusinessEntityID. Nếu có StoreID, ưu tiên tên cửa hàng, kể cả khi đồng thời có PersonID. CONCAT_WS bỏ qua phần NULL; NULLIF biến tên rỗng thành NULL để COALESCE cung cấp Unknown.

**Giải thích các bước:**

- Customer không có tên người. PersonID mới là cầu nối sang Person; StoreID nối sang Store.
- Hai LEFT JOIN giữ khách thiếu một trong hai loại thông tin. CASE ưu tiên StoreID theo đúng đề, kể cả khách có cả hai ID.
- CONCAT_WS chèn khoảng trắng giữa các phần tên có giá trị và bỏ NULL. NULLIF đổi chuỗi rỗng thành NULL; COALESCE cuối cùng cung cấp Unknown nếu không lấy được tên.

```sql
SELECT c.CustomerID, c.AccountNumber, c.PersonID, c.StoreID, -- Giữ khóa khách và hai khóa liên kết tên.
    CASE -- Chọn nguồn tên theo loại khách.
        WHEN c.StoreID IS NOT NULL THEN COALESCE(s.Name, N'Unknown') -- Có StoreID thì ưu tiên tên cửa hàng.
        ELSE COALESCE(NULLIF(CONCAT_WS(N' ', p.FirstName, p.MiddleName, p.LastName), N''), N'Unknown') -- Ghép tên người, xử lý thiếu tên.
    END AS CustomerName -- Đặt tên chung cho tên khách.
FROM Sales.Customer AS c -- Mọi khách hàng đều phải được giữ.
LEFT JOIN Person.Person AS p ON p.BusinessEntityID = c.PersonID -- Nối người bằng PersonID, không phải CustomerID.
LEFT JOIN Sales.Store AS s ON s.BusinessEntityID = c.StoreID -- Nối cửa hàng bằng StoreID.
ORDER BY c.CustomerID; -- Sắp mã khách tăng dần.
```

**Kiểm tra:** 19.820 dòng. CONCAT_WS có sẵn trong SQL Server của bạn. Không đổi LEFT JOIN thành INNER JOIN vì khách cửa hàng có thể thiếu PersonID.

<a id="bai-18"></a>

### Bài 18 — Chi tiết bán hàng

**Đề bài:**

JOIN header, detail, Product, chỉ lấy đơn đã giao năm 2024. Trả SalesOrderID, SalesOrderDetailID, OrderDate, CustomerID, ProductID, ProductName, OrderQty, UnitPrice, UnitPriceDiscount, LineTotal. Thêm cột tự tính thành tiền để so với LineTotal.

**Cách hiểu:** đầu ra có cấp độ dòng hàng, nên một SalesOrderID xuất hiện nhiều lần là bình thường. Giá bán phải lấy từ detail; ListPrice hiện tại của Product không phản ánh chắc chắn giá bán lúc đặt đơn.

**Giải thích các bước:**

- JOIN header/detail chuyển cấp dữ liệu từ một dòng mỗi đơn sang một dòng mỗi mục bán. SalesOrderID lặp lại là đúng ở báo cáo này.
- OrderQty nhân UnitPrice thành tiền trước giảm; nhân (1 - UnitPriceDiscount) ra tiền sau giảm.
- Ép decimal trước phép nhân giữ độ chính xác. Không dùng ListPrice để tính lại lịch sử vì giá niêm yết hiện tại có thể khác giá thực bán.

```sql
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
```

**Kiểm tra:** 56.721 dòng; tổng OrderQty = 131.936. UnitPriceDiscount = 0.10 nghĩa là giảm 10%.

<a id="bai-19"></a>

### Bài 19 — Cây danh mục

**Đề bài:**

Hiển thị đủ sản phẩm với ProductID, ProductName, SubcategoryName, CategoryName. Sản phẩm thiếu phân loại vẫn có mặt, tên phân loại hiển thị `Chưa phân loại`. Dùng alias để phân biệt ba cột Name.

**Cách hiểu:** đi từ sản phẩm lên danh mục con rồi danh mục chính. Cả hai nối đều LEFT JOIN để sản phẩm thiếu phân loại không biến mất ở bước thứ hai.

**Giải thích các bước:**

- LEFT JOIN thứ nhất tra danh mục con từ ProductSubcategoryID. LEFT JOIN thứ hai tiếp tục tra danh mục chính từ bảng con.
- Nếu đổi JOIN thứ hai thành INNER JOIN, sản phẩm thiếu bảng con sẽ bị loại ở bước đó dù JOIN đầu là LEFT.
- COALESCE thay tên thiếu thành nhãn; nó không gán thật sản phẩm vào một danh mục mới trong database.

```sql
SELECT p.ProductID, p.Name AS ProductName, -- Hiển thị sản phẩm gốc.
    COALESCE(ps.Name, N'Chưa phân loại') AS SubcategoryName, -- Thay tên danh mục con còn thiếu.
    COALESCE(pc.Name, N'Chưa phân loại') AS CategoryName -- Thay tên danh mục chính còn thiếu.
FROM Production.Product AS p -- Product là tập phải giữ đủ.
LEFT JOIN Production.ProductSubcategory AS ps ON ps.ProductSubcategoryID = p.ProductSubcategoryID -- Tra danh mục con nếu có.
LEFT JOIN Production.ProductCategory AS pc ON pc.ProductCategoryID = ps.ProductCategoryID -- Tra tiếp danh mục chính nếu có.
ORDER BY p.ProductID; -- Sắp theo sản phẩm.
```

**Kiểm tra:** 504 dòng, có 209 sản phẩm không có ProductSubcategoryID.

<a id="bai-20"></a>

### Bài 20 — Khách có 0 đơn trong năm

**Đề bài:**

Trả đủ 19.820 Customer, kèm số đơn đã giao năm 2024 và SUM(SubTotal). Khách không mua trong năm có cả hai chỉ tiêu bằng 0. Không JOIN detail nếu chưa cần thông tin sản phẩm.

**Cách hiểu:** đặt điều kiện năm và trạng thái trong ON để chỉ quyết định đơn nào được ghép, không loại khách khỏi bảng bên trái. COUNT(h.SalesOrderID) bỏ dòng NULL đại diện cho khách chưa mua; COUNT(*) sẽ đếm dòng đó thành 1.

**Giải thích các bước:**

- ON quy định những đơn nào được phép ghép vào khách: đúng CustomerID, đã giao và thuộc năm 2024.
- Khách không có đơn phù hợp vẫn có một dòng phía trái với các cột h là NULL. COUNT(h.SalesOrderID) bỏ dòng NULL đó và trả 0.
- SUM trả NULL khi không có tiền để cộng; COALESCE đổi thành 0. Nếu đặt điều kiện ngày ở WHERE ngoài thì khách thiếu đơn sẽ biến mất.

```sql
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
```

**Kiểm tra:** 19.820 dòng, tổng OrderCount = 14.244. Khách mua năm khác nhưng không mua năm 2024 cũng có OrderCount = 0.

<a id="bai-21"></a>

### Bài 21 — Khách chưa từng đặt đơn

**Đề bài:**

Dùng LEFT JOIN tìm khách không có bất kỳ đơn nào trên toàn bộ lịch sử, bất kể Status. So sánh ý nghĩa với số đơn bằng 0 ở bài 20.

**Cách hiểu:** không lọc năm hoặc trạng thái vì đề hỏi chưa có bất kỳ đơn nào trong toàn bộ lịch sử. NULL trên khóa đơn sau LEFT JOIN cho biết không tìm được đơn khớp.

**Giải thích các bước:**

- LEFT JOIN thử tìm mọi đơn của từng khách; không giới hạn năm hoặc Status.
- SalesOrderID là khóa không NULL trong header thật. Vì vậy h.SalesOrderID IS NULL sau JOIN biểu thị không tìm thấy đơn tương ứng.
- Khách mua năm 2023 nhưng không mua 2024 được giữ ở nhóm số đơn 0 của bài 20, nhưng không được giữ ở bài này vì đã từng có đơn.

```sql
SELECT c.CustomerID, c.PersonID, c.StoreID -- Giữ thông tin để biết khách là người hay cửa hàng.
FROM Sales.Customer AS c -- Xét mọi tài khoản khách hàng.
LEFT JOIN Sales.SalesOrderHeader AS h ON h.CustomerID = c.CustomerID -- Tìm bất kỳ đơn nào của khách.
WHERE h.SalesOrderID IS NULL -- Chỉ giữ khách hoàn toàn không có đơn ghép được.
ORDER BY c.CustomerID; -- Sắp danh sách khách chưa đặt hàng.
```

**Kiểm tra:** 701 khách. Đây là điều kiện chặt hơn chưa mua trong riêng năm 2024 ở bài 20.

<a id="bai-22"></a>

### Bài 22 — Sản phẩm chưa bán

**Đề bài:**

Tìm sản phẩm chưa xuất hiện trong đơn đã giao nào trên toàn bộ lịch sử. Dùng LEFT JOIN với tập ProductID đã bán; giữ cả sản phẩm hoàn toàn chưa có detail.

**Cách hiểu:** tạo tập mã đã bán bằng DISTINCT, rồi LEFT JOIN vào Product. Tập con chỉ có một dòng mỗi ProductID nên không nhân bản sản phẩm; WHERE NULL lấy phần không có trong tập đã bán.

**Giải thích các bước:**

- CTE SoldProducts giữ ProductID từng có trong đơn đã giao. DISTINCT giúp mỗi mã chỉ còn một dòng.
- LEFT JOIN giữ toàn bộ Product; sản phẩm chưa bán không tìm được mã trong SoldProducts nên sp.ProductID trở thành NULL.
- WHERE kiểm tra sp.ProductID, là phía được ghép, chứ không kiểm tra p.ProductID vốn luôn có giá trị ở bảng sản phẩm.

```sql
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
```

**Kiểm tra:** 238 sản phẩm chưa bán trong toàn bộ lịch sử. Đây tình cờ cũng bằng số sản phẩm khác nhau được bán riêng năm 2024, nhưng hai chỉ tiêu có ý nghĩa khác nhau.

<a id="bai-23"></a>

### Bài 23 — Doanh thu danh mục

**Đề bài:**

Năm 2024, tính ProductCategoryID, CategoryName, số lượng bán và SUM(LineTotal). Giữ mọi danh mục, không phát sinh là 0. Kiểm tra riêng có dòng bán nào thiếu danh mục không để tránh bỏ sót khi đối soát tổng.

**Cách hiểu:** tổng hợp giao dịch về ProductCategoryID trước, rồi LEFT JOIN vào bảng danh mục để giữ danh mục không bán. Truy vấn thứ hai kiểm tra riêng dòng bán thiếu phân loại; nếu có thì không được giả định tổng danh mục bằng toàn bộ doanh thu detail.

**Giải thích các bước:**

- CTE cộng tiền và số lượng theo mã danh mục, rồi báo cáo chính LEFT JOIN kết quả vào bảng chứa đủ bốn danh mục.
- Dòng bán thiếu danh mục có thể đi vào nhóm ProductCategoryID NULL trong CTE; nhóm đó không tự ghép được vào một danh mục thật.
- Truy vấn kiểm tra riêng cho biết phần doanh thu chưa phân loại có bị bỏ ngoài bảng danh mục không. Không khẳng định đối soát khớp trước khi kiểm tra điều này.

```sql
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
```

**Kiểm tra:** 4 danh mục. Doanh thu Bikes = 36,313,572.48; Components = 5,612,935.34; Clothing = 1,068,708.93; Accessories = 676,672.75.

<a id="bai-24"></a>

### Bài 24 — Doanh thu vùng

**Đề bài:**

Năm 2024, trả đủ SalesTerritory với TerritoryID, Name, CountryRegionCode, [Group], số đơn đã giao và SUM(SubTotal). Vùng không có đơn hiển thị 0. Tính từ header để tránh nhân lặp tiền đơn.

**Cách hiểu:** không cần detail vì cả số đơn và SubTotal đã có trên header. Giữ vùng ở phía trái, điều kiện đơn ở ON để vùng không có giao dịch vẫn còn.

**Giải thích các bước:**

- Bảng Territory đứng trái để giữ đủ vùng. Các điều kiện năm và Status nằm trong ON để chỉ lọc đơn tham gia nối.
- COUNT(h.SalesOrderID) đếm đơn và SUM(h.SubTotal) cộng tiền. Không nối detail vì không cần chỉ tiêu cấp sản phẩm.
- TerritoryID lấy từ header thể hiện vùng của giao dịch. Dùng vùng trên Customer có thể đổi cách phân bổ doanh thu lịch sử.

```sql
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
```

**Kiểm tra:** 10 dòng; tổng OrderCount = 14.244 nếu mọi đơn năm 2024 có vùng hợp lệ.

## Nhóm D — Subquery, EXISTS và tập hợp

<a id="bai-25"></a>

### Bài 25 — Giá trên trung bình

**Đề bài:**

Tìm sản phẩm có ListPrice cao hơn trung bình ListPrice của các sản phẩm có ListPrice > 0. Ghi rõ tập tính trung bình, không để giá 0 làm đổi ý nghĩa so sánh.

**Cách hiểu:** subquery trả một giá trị là giá trung bình của sản phẩm có giá dương. WHERE ngoài so từng sản phẩm với giá đó. Hai alias p và p2 chỉ phân biệt hai vai trò đọc cùng bảng.

**Giải thích các bước:**

- Subquery trả đúng một số: trung bình giá của 304 sản phẩm có giá dương.
- Mỗi ListPrice ở truy vấn ngoài được so với cùng một số đó. Không có tham chiếu p trong subquery nên đây là subquery không tương quan.
- Vì mốc trung bình là số dương, điều kiện lớn hơn mốc tự loại giá 0. Tuy vậy bộ lọc giá dương trong subquery vẫn bắt buộc để tính đúng mốc.

```sql
SELECT p.ProductID, p.Name, p.ListPrice -- Trả sản phẩm vượt giá trung bình.
FROM Production.Product AS p -- Đây là tập sản phẩm cần xét từng dòng.
WHERE p.ListPrice > ( -- So giá dòng ngoài với một giá trị do subquery trả về.
    SELECT AVG(CAST(p2.ListPrice AS decimal(19,4))) -- Tính giá trung bình với kiểu decimal.
    FROM Production.Product AS p2 -- Đọc tập dùng làm mốc so sánh.
    WHERE p2.ListPrice > 0 -- Chỉ đưa giá dương vào mẫu số và tổng tính trung bình.
) -- Kết thúc subquery một giá trị.
ORDER BY p.ListPrice DESC, p.ProductID; -- Giá cao trước, phá hòa bằng mã.
```

**Lưu ý:** không lọc giá 0 trong subquery sẽ làm giảm giá trung bình và thay đổi kết quả, dù điều kiện ngoài nhìn gần giống nhau.

**Kiểm tra:** 112 sản phẩm vượt trung bình giá dương.

<a id="bai-26"></a>

### Bài 26 — So với danh mục con

**Đề bài:**

Dùng correlated subquery tìm sản phẩm có giá cao hơn trung bình của chính ProductSubcategoryID đó. Cả sản phẩm đầu ra và tập tính trung bình phải có ListPrice > 0; loại sản phẩm chưa có ProductSubcategoryID.

**Cách hiểu:** WHERE `p2.ProductSubcategoryID = p.ProductSubcategoryID` buộc subquery chỉ tính trung bình trong cùng danh mục con với sản phẩm đang xét. Bỏ điều kiện này sẽ biến thành so với trung bình toàn bảng.

**Giải thích các bước:**

- Với một dòng p thuộc danh mục con 7, điều kiện p2.ProductSubcategoryID = p.ProductSubcategoryID chỉ đưa các sản phẩm danh mục 7 vào AVG.
- WHERE trong subquery quyết định tập dùng tính trung bình. WHERE ngoài quyết định sản phẩm nào được trả ra sau khi so với trung bình nhóm.
- Bỏ điều kiện tương quan sẽ so với trung bình chung toàn bảng. Đây là cùng nguyên tắc với việc tìm doanh thu MIN riêng theo TerritoryID mà bạn đã hỏi.

```sql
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
```

**Điểm cần nhớ:** subquery tương quan được giải thích theo từng dòng ngoài; optimizer có thể chọn cách thực thi khác thay vì thật sự chạy riêng từng lần.

**Kiểm tra:** 116 sản phẩm thỏa điều kiện.

<a id="bai-27"></a>

### Bài 27 — EXISTS

**Đề bài:**

Tìm khách đã mua ít nhất một sản phẩm thuộc danh mục `Bikes` năm 2024 qua đơn đã giao. Mỗi CustomerID xuất hiện một lần dù mua nhiều xe hoặc nhiều đơn.

**Cách hiểu:** EXISTS chỉ hỏi có ít nhất một dòng phù hợp hay không. SELECT 1 là giá trị minh họa; EXISTS không cần lấy tên hay doanh thu từ subquery. Nhờ xuất từ Customer, khách mua nhiều đơn vẫn chỉ có một dòng.

**Giải thích các bước:**

- Điều kiện h.CustomerID = c.CustomerID giới hạn kiểm tra về đúng khách đang xét.
- Các JOIN bên trong đi từ đơn tới sản phẩm rồi lên danh mục để xác nhận có mặt hàng Bikes trong kỳ.
- EXISTS chỉ cần câu trả lời có/không. Một khách có 20 dòng bán phù hợp vẫn làm điều kiện đúng một lần, không tạo 20 dòng khách ở đầu ra.

```sql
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
```

**Lưu ý:** INNER JOIN trực tiếp từ Customer đến detail có thể lặp khách; EXISTS tránh việc phải DISTINCT ở đầu ra.

**Kiểm tra:** 5.796 khách mua Bikes trong phạm vi đề.

<a id="bai-28"></a>

### Bài 28 — NOT EXISTS

**Đề bài:**

Tìm khách không có đơn đã giao năm 2024 bằng NOT EXISTS. Đối chiếu với các dòng số đơn 0 ở bài 20; giải thích vì sao khác khách chưa từng đặt đơn ở bài 21.

**Cách hiểu:** điều kiện tương quan giới hạn đơn theo đúng khách; NOT EXISTS giữ khách khi không có đơn đạt đủ trạng thái và ngày. Khách từng mua năm khác vẫn có thể được giữ.

**Giải thích các bước:**

- NOT EXISTS đúng khi không có bất kỳ dòng header nào thỏa toàn bộ điều kiện trong subquery.
- Bỏ tương quan CustomerID sẽ khiến mọi khách cùng được kiểm tra trên toàn bộ đơn năm 2024 và làm sai kết quả.
- Khách không mua năm 2024 gồm cả người đã mua năm khác và người chưa từng mua. Vì vậy nhóm này lớn hơn 701 khách chưa từng có đơn.

```sql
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
```

**Kiểm tra:** 8.675 khách = 19.820 trừ 11.145 khách mua năm 2024. Danh sách phải khớp các dòng OrderCount = 0 của bài 20, không chỉ gồm 701 khách chưa từng mua.

<a id="bai-29"></a>

### Bài 29 — Đơn lớn hơn trung bình

**Đề bài:**

Trong các đơn đã giao năm 2024, tìm đơn có SubTotal lớn hơn SubTotal trung bình của chính tập đó. Trả SalesOrderID, OrderDate, CustomerID, SubTotal.

**Cách hiểu:** CTE lọc phạm vi một lần, sau đó cả tập đầu ra và mẫu tính trung bình đều đọc cùng CTE. Header có một dòng mỗi đơn nên AVG(SubTotal) là giá trị trung bình một đơn.

**Giải thích các bước:**

- Orders2024 định nghĩa cùng một phạm vi chuẩn cho cả danh sách cần xét và tập tính AVG.
- Subquery trả trung bình SubTotal từng đơn; WHERE ngoài chỉ giữ đơn có giá trị lớn hơn số đó.
- Không cần SUM trước ở đây vì header đã có một dòng mỗi đơn. Nếu nguồn là detail thì phải tổng hợp về từng đơn trước khi lấy trung bình đơn.

```sql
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
```

**Lưu ý:** AVG(LineTotal) trên detail là trung bình dòng hàng, không tương đương trung bình một đơn.

**Kiểm tra:** 1.005 đơn vượt giá trị trung bình năm 2024.

<a id="bai-30"></a>

### Bài 30 — Top khách

**Đề bài:**

Dùng CTE hoặc derived table tổng hợp SubTotal theo CustomerID năm 2024, lấy đúng 10 khách doanh thu cao nhất. Phá hòa bằng CustomerID nhỏ hơn. Ghép tên theo quy tắc bài 17 sau khi tổng hợp.

**Cách hiểu:** tổng hợp trước, TOP sau, rồi mới tra tên. Tập tên không làm tăng số đơn hoặc tiền vì tiền đã được cố định ở cấp khách.

**Giải thích các bước:**

- CustomerRevenue gom nhiều đơn thành một dòng tiền mỗi khách; TopCustomers sắp tiền gốc và lấy đúng 10 dòng.
- Tra tên sau khi chọn top giúp phần nối tên không tham gia phép đếm/cộng giao dịch.
- ORDER BY ở SELECT ngoài vẫn cần vì thứ tự dùng chọn TOP bên trong CTE không bảo đảm thứ tự trình bày cuối.

```sql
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
```

**Kiểm tra:** đúng 10 khách, sắp xếp bằng doanh thu chưa làm tròn.

<a id="bai-31"></a>

### Bài 31 — UNION và UNION ALL

**Đề bài:**

Tập A là CustomerID mua qua đơn đã giao năm 2023; tập B tương tự cho năm 2024. Mỗi tập không trùng nội bộ. Ghép bằng UNION rồi UNION ALL; giải thích chênh lệch số dòng theo khách mua cả hai năm.

**Cách hiểu:** DISTINCT loại trùng bên trong mỗi năm. UNION tiếp tục loại khách xuất hiện ở cả hai năm; UNION ALL giữ hai lần xuất hiện của khách mua cả hai năm. CTE chỉ có hiệu lực một câu lệnh nên phải khai báo lại cho truy vấn thứ hai.

**Giải thích các bước:**

- DISTINCT trong A/B loại nhiều đơn của một khách trong cùng năm; như vậy một người xuất hiện tối đa một lần mỗi tập.
- UNION loại phần khách chung giữa hai tập; UNION ALL giữ cả hai lần xuất hiện của người mua cả hai năm.
- CTE chỉ có hiệu lực với một câu lệnh ngay sau định nghĩa. Phải khai báo lại A/B cho truy vấn thứ hai; chúng không tồn tại như bảng lâu dài.

```sql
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
```

**Kiểm tra:** A có 3.155 khách, B có 11.145 khách, UNION ALL có 14.300 dòng. Số dòng UNION ALL trừ số dòng UNION bằng số khách mua cả hai năm.

UNION có 12.494 dòng; số khách mua cả hai năm là 14.300 - 12.494 = 1.806.

## Nhóm E — Hàm ngày, CTE và window function

<a id="bai-32"></a>

### Bài 32 — Thời gian giao

**Đề bài:**

Trên toàn bộ lịch sử đơn đã giao có ShipDate, tính DATEDIFF theo ngày từ OrderDate đến ShipDate. Tìm mọi đơn có số ngày lớn nhất. Giải thích vì sao không dùng ModifiedDate thay OrderDate.

**Cách hiểu:** DATEDIFF(day, ...) đếm số ranh giới ngày đã đi qua, không phải số khoảng 24 giờ tròn. Tính số ngày mỗi đơn trước rồi lấy MAX của cột đó; điều kiện bằng MAX giữ mọi đồng hạng.

**Giải thích các bước:**

- CTE tạo DaysToShip cho mỗi đơn có ngày giao. MAX tìm số ngày lớn nhất của tập đã tính.
- WHERE DaysToShip = MAX(...) giữ mọi đơn đồng hạng. TOP (1) sẽ bỏ các trường hợp còn lại nếu có nhiều đơn cùng lớn nhất.
- DATEDIFF(day) đếm số lần đi qua ranh giới ngày; nó không đo chính xác số khoảng 24 giờ khi ngày có phần giờ.

```sql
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
```

**Lưu ý:** ModifiedDate là ngày sửa bản ghi, không biểu diễn thời điểm đặt đơn.

**Kiểm tra:** 9 đơn cùng đạt thời gian giao lớn nhất, nên không chỉ lấy TOP (1).

<a id="bai-33"></a>

### Bài 33 — Đơn mới nhất mỗi khách

**Đề bài:**

Dùng ROW_NUMBER lấy đúng một đơn đã giao mới nhất mỗi khách trên toàn bộ lịch sử. Nếu cùng OrderDate, chọn SalesOrderID lớn hơn. Trả CustomerID, SalesOrderID, OrderDate, SubTotal; không cần bổ sung khách chưa có đơn.

**Cách hiểu:** PARTITION BY tách chuỗi đánh số riêng cho mỗi khách; ORDER BY trong OVER đặt đơn mới nhất lên số 1. WHERE bên ngoài lọc số 1 vì không thể dùng alias window trong WHERE cùng SELECT tạo nó.

**Giải thích các bước:**

- PARTITION BY CustomerID chia tập thành các nhóm độc lập. Trong mỗi khách, thứ tự ngày giảm dần đưa đơn mới nhất lên trước.
- SalesOrderID DESC phá hòa cùng ngày; ROW_NUMBER bảo đảm chỉ một dòng mang rn = 1 mỗi khách.
- Lọc rn = 1 ở SELECT ngoài vì window function được tính sau WHERE của cấp tạo nó. Không dùng MAX(OrderDate) đơn lẻ để suy ra các cột còn lại.

```sql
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
```

**Kiểm tra:** 19.119 dòng, mỗi CustomerID một lần. Khách chưa có đơn không được tạo dòng ở đây.

<a id="bai-34"></a>

### Bài 34 — Xếp hạng sản phẩm

**Đề bài:**

Tổng hợp LineTotal năm 2024 cho từng sản phẩm có danh mục chính; sản phẩm chưa bán có doanh thu 0. DENSE_RANK theo doanh thu giảm dần trong mỗi ProductCategoryID, lấy hạng <= 3. Giữ đồng hạng, không thêm ProductID vào biểu thức xếp hạng. Loại sản phẩm chưa phân loại khỏi bài này.

**Cách hiểu:** có ba bước: tổng hợp bán theo sản phẩm; gắn vào toàn bộ sản phẩm đã phân loại, thiếu bán thì 0; xếp hạng trong danh mục. DENSE_RANK cho các doanh thu bằng nhau cùng hạng và không bỏ số hạng tiếp theo.

**Giải thích các bước:**

- ProductSales chỉ có sản phẩm đã bán, nhưng ClassifiedProducts bắt đầu lại từ mọi sản phẩm có danh mục rồi LEFT JOIN để thêm các mã chưa bán với doanh thu 0.
- DENSE_RANK xét doanh thu trong mỗi danh mục: 100, 100, 80, 60 nhận hạng 1, 1, 2, 3.
- Điều kiện hạng <= 3 chọn ba mức doanh thu cao nhất và có thể hơn ba sản phẩm. ProductID chỉ xuất hiện ở ORDER BY ngoài để không phá đồng hạng.

```sql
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
```

**Lưu ý:** thêm ProductID vào ORDER BY trong DENSE_RANK sẽ phá đồng hạng, trái đề bài. Ba hạng có thể trả hơn ba sản phẩm mỗi danh mục.

**Kiểm tra trên dataset hiện tại:** 12 dòng, ba sản phẩm mỗi danh mục. Logic vẫn giữ thêm dòng nếu dữ liệu phát sinh đồng hạng.

<a id="bai-35"></a>

### Bài 35 — Doanh thu lũy kế

**Đề bài:**

Dùng CTE tổng hợp SubTotal theo 12 tháng năm 2024, sau đó SUM OVER tính lũy kế từ đầu năm. Ghi rõ khung `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, sắp xếp bằng ngày đầu tháng.

**Cách hiểu:** GROUP BY tạo một dòng/tháng trước. SUM OVER cộng các dòng tháng từ đầu tập đến dòng hiện tại mà không làm mất dòng tháng. ORDER BY ngoài vẫn cần để sắp kết quả hiển thị.

**Giải thích các bước:**

- GROUP BY tạo 12 dòng tháng. SUM OVER tính thêm một cột cho từng dòng tháng, không gom cả báo cáo về một dòng.
- UNBOUNDED PRECEDING là đầu tập; CURRENT ROW là dòng tháng hiện tại. Lũy kế tháng 03 gồm tiền tháng 01 + 02 + 03.
- Không làm tròn doanh thu tháng trước khi cộng lũy kế. Chỉ CAST ra 2 số lẻ khi hiển thị kết quả cuối.

```sql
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
```

**Kiểm tra:** 12 dòng; cuối tháng 12 lũy kế = 43,671,889.50. Dataset này có đủ tháng; nếu một dataset khác thiếu tháng thì cần lịch tháng như bài 39 để bổ sung.

<a id="bai-36"></a>

### Bài 36 — Tăng trưởng tháng

**Đề bài:**

Từ doanh thu tháng năm 2024, dùng LAG lấy tháng trước, tính chênh lệch và phần trăm tăng/giảm. Tháng 01 trả NULL vì chỉ xét năm 2024; mẫu số bằng 0 cũng trả NULL bằng NULLIF.

**Cách hiểu:** LAG lấy giá trị dòng tháng liền trước trong tập năm 2024. Tháng 01 không có dòng trước nên NULL; NULLIF biến mẫu số 0 thành NULL để tránh lỗi chia cho 0. Hai tầng CTE giúp không phải lặp biểu thức LAG.

**Giải thích các bước:**

- LAG(Revenue) lấy doanh thu dòng đứng trước theo MonthStart. Dataset có đủ tháng nên dòng trước cũng chính là tháng lịch trước.
- RevenueChange = tháng này - tháng trước; GrowthPercent chia chênh lệch cho tháng trước và nhân 100.
- NULLIF(PreviousRevenue, 0) làm mẫu số 0 thành NULL. Tháng 01 không có dòng trước nên phép tính tự cho NULL.

```sql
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
```

**Kiểm tra:** tháng 01 có PreviousRevenue, RevenueChange, GrowthPercent đều NULL. Với dữ liệu thiếu tháng, LAG là dòng trước chứ không tự bảo đảm tháng lịch trước, nên phải bổ sung lịch khi cần.

<a id="bai-37"></a>

### Bài 37 — Tỷ trọng vùng

**Đề bài:**

Từ bài 24, dùng SUM OVER tính tổng doanh thu các vùng và tỷ trọng mỗi vùng. Dùng số chưa làm tròn; tổng tỷ trọng trước làm tròn bằng 100% nếu toàn bộ đơn trong phạm vi đã có vùng.

**Cách hiểu:** GROUP BY tạo doanh thu từng vùng. `SUM(Revenue) OVER ()` không có PARTITION BY nên dùng mọi dòng vùng làm một tập tổng; mỗi dòng vẫn được giữ để chia tỷ trọng.

**Giải thích các bước:**

- TerritoryRevenue tạo một dòng mỗi vùng trước khi tính window; SUM(Revenue) OVER () cộng trên toàn bộ các dòng vùng.
- OVER () không có PARTITION BY nên mỗi vùng dùng cùng một tổng làm mẫu số.
- Chỉ làm tròn tỷ lệ khi xuất. Tổng các tỷ lệ đã làm tròn có thể khác 100 một chút dù công thức và tổng tiền vẫn đúng.

```sql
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
```

**Kiểm tra:** 10 dòng. Tổng phần trăm trước làm tròn = 100%; tổng các phần trăm đã hiển thị trên dataset này là **100.02%** do làm tròn riêng 10 vùng. Đây là sai lệch trình bày; hãy đối soát bằng giá trị chưa làm tròn thay vì yêu cầu các ô đã làm tròn phải cộng đúng 100%.

<a id="bai-38"></a>

### Bài 38 — Chuyển dòng thành cột

**Đề bài:**

Tạo báo cáo SubTotal năm 2024, mỗi dòng một TerritoryID/Name, cột từ tháng 01 đến 12. Giữ đủ 10 vùng, ô không phát sinh là 0. Dùng PIVOT hoặc SUM(CASE...).

**Cách hiểu:** SUM(CASE...) là tổng hợp có điều kiện. Mỗi cột chỉ cộng SubTotal của một tháng; ON giới hạn cùng năm nên MONTH không vô tình trộn nhiều năm. ELSE 0 và COALESCE xử lý ô không phát sinh.

**Giải thích các bước:**

- Mỗi SUM CASE là một phép cộng có điều kiện theo số tháng, nên 12 biểu thức tạo ra 12 cột.
- Điều kiện năm trong ON ngăn tháng 01 của các năm khác bị cộng vào M01.
- GROUP BY giữ một dòng mỗi vùng; bắt đầu từ Territory và LEFT JOIN giữ vùng không có đơn. ELSE 0/COALESCE điền các ô không phát sinh.

```sql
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
```

**Kiểm tra:** 10 dòng với 12 cột tiền tháng. Cộng từng cột trước làm tròn tương ứng với doanh thu tháng bài 13 nếu không có đơn thiếu vùng.

## Nhóm F — Mini project phân tích dữ liệu

<a id="bai-39"></a>

### Bài 39 — Báo cáo kinh doanh năm 2024

**Đề bài:**

- Mỗi tháng một dòng: MonthStart, OrderCount, PurchasingCustomers, Revenue, AOV, UnitsSold.
- OrderCount đếm đơn đã giao; PurchasingCustomers đếm CustomerID khác nhau; Revenue dùng SubTotal; AOV = Revenue / OrderCount; UnitsSold là SUM(OrderQty) của các đơn đó.
- Tổng hợp detail theo SalesOrderID trước khi JOIN nếu muốn lấy số lượng bán cùng chỉ tiêu header. Mỗi đơn chỉ đóng góp SubTotal một lần.
- Giữ đủ 12 tháng; viết 3 nhận xét về tháng doanh thu cao nhất, thấp nhất và sự khác nhau giữa tăng số đơn với tăng AOV.

**Đầu ra:** bảng 12 dòng và nhận xét bằng comment SQL. AOV năm không phải trung bình đơn giản của 12 AOV tháng.

**Cách hiểu từng bước:**

1. Months tạo sẵn 12 ngày đầu tháng, độc lập việc có đơn hay không.
2. OrderUnits gom detail về đúng một dòng/đơn. Nếu JOIN detail thô rồi SUM(SubTotal), một đơn nhiều mặt hàng sẽ bị cộng tiền nhiều lần.
3. MonthlyStats tổng hợp header kèm số lượng đã gom, mỗi đơn vẫn xuất hiện một lần trước GROUP BY.
4. LEFT JOIN kết quả vào Months để tháng trống vẫn còn. AOV là tổng tiền chia tổng đơn; NULLIF ngăn chia cho 0.

**Giải thích các bước:**

- Một đơn có ba dòng detail phải chỉ đóng góp một SubTotal vào doanh thu; OrderUnits biến ba dòng đó thành một dòng số lượng trước khi nối.
- MonthlyStats đếm/cộng trên tập một dòng mỗi đơn. Lịch Months ở ngoài giữ đủ tháng, kể cả tháng trống.
- AOV = Revenue / OrderCount. Khách mua khác nhau trong cả năm phải đếm lại trên toàn năm, không cộng số khách của 12 tháng.

```sql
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
```

**Kiểm tra:** 12 dòng, tổng OrderCount = 14.244, tổng UnitsSold = 131.936. Không cộng PurchasingCustomers của 12 tháng để suy ra 11.145 khách khác nhau cả năm. Tháng không bán có AOV NULL vì giá trị trung bình chưa xác định.

**Ví dụ về làm tròn:** cộng 12 giá trị Revenue đã hiển thị sẽ được **43,671,889.51**, trong khi tổng tiền gốc cả năm rồi làm tròn là **43,671,889.50**. Chênh lệch 0.01 đến từ việc làm tròn từng tháng. Khi đối soát tổng, dùng SUM(SubTotal) từ dữ liệu gốc hoặc tổng doanh thu tháng chưa CAST về 2 số lẻ.

<a id="bai-40"></a>

### Bài 40 — Khách mới và khách quay lại

**Đề bài:**

- Từ **toàn bộ lịch sử** đơn đã giao, xác định FirstPurchaseDate từng CustomerID.
- Từng tháng năm 2024: khách mới có tháng mua đầu tiên trùng tháng báo cáo; khách quay lại mua trong tháng và đã mua từ tháng trước.
- Mỗi khách thuộc đúng một nhóm trong một tháng, bất kể số đơn. Khách chưa mua không được tính.
- Kiểm tra NewCustomers + ReturningCustomers = PurchasingCustomers mỗi tháng.

**Đầu ra:** MonthStart, NewCustomers, ReturningCustomers, PurchasingCustomers. Không chỉ lọc năm 2024 trước khi tìm lần mua đầu tiên, vì sẽ coi nhầm khách cũ là khách mới.

**Cách hiểu từng bước:** tìm tháng mua đầu tiên trên toàn bộ lịch sử trước; tạo tập một dòng/khách/tháng năm 2024; so sánh tháng mua đầu tiên với tháng hoạt động; cuối cùng ghép lịch để có đủ 12 tháng. Một khách mua nhiều đơn trong tháng vẫn chỉ được đếm một lần.

**Giải thích các bước:**

- FirstPurchase đọc đủ lịch sử để biết người đã mua từ 2022/2023. Chỉ tập hoạt động mới bị giới hạn năm 2024.
- CustomerMonths dùng DISTINCT CustomerID và MonthStart, nên mỗi khách chỉ góp một lần trong từng tháng.
- So tháng đầu với tháng hoạt động: bằng nhau là mới, nhỏ hơn là quay lại. Hai nhóm rời nhau và bao phủ mọi khách đang mua trong tháng.

```sql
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
```

**Kiểm tra:** tháng 01 có 295 khách mới + 105 quay lại = 400 khách mua. Đẳng thức NewCustomers + ReturningCustomers = PurchasingCustomers phải đúng ở từng dòng.

<a id="bai-41"></a>

### Bài 41 — RFM với ngày phân tích cố định

**Đề bài:**

- Khai báo `@AsOfDate DATE = '20250701'`. Dùng toàn bộ đơn đã giao có OrderDate < @AsOfDate.
- Mỗi khách từng mua một dòng: CustomerID, LastPurchaseDate, Recency, Frequency, Monetary.
- Recency = DATEDIFF theo ngày từ lần mua cuối đến @AsOfDate; Frequency = số đơn; Monetary = SUM(SubTotal).
- CASE theo thứ tự: `VIP` nếu Frequency >= 3 và Monetary >= 10000; nếu chưa là VIP và Recency > 180 thì `Cần chăm sóc`; còn lại `Thông thường`.
- Thêm tên đại diện khách và đếm khách từng nhóm. Không để Frequency tăng do JOIN detail.

**Đầu ra:** bảng RFM và bảng tổng hợp nhóm. Quy tắc phân nhóm dùng để luyện SQL, không phải mô hình khách hàng đã kiểm chứng cho doanh nghiệp.

**Cách hiểu từng bước:** cố định ngày phân tích để kết quả không đổi theo ngày máy chạy; tổng hợp lịch sử thành một dòng/khách; CASE phân nhóm theo thứ tự ưu tiên; tra tên sau tổng hợp. Lưu kết quả vào bảng tạm để vừa xem từng khách, vừa GROUP BY đếm nhóm mà không phải lặp cả truy vấn.

Bảng `#RFMAnswer` chỉ tồn tại trong phiên kết nối, không sửa dữ liệu nguồn. DROP IF EXISTS giúp chạy lại chính bài này.

**Giải thích các bước:**

- Mốc phân tích cố định làm kết quả có thể tái lập. WHERE OrderDate < @AsOfDate loại giao dịch ở/sau thời điểm phân tích.
- COUNT(*) trên header là Frequency; MAX(OrderDate) cung cấp ngày cuối cho Recency; SUM(SubTotal) là Monetary.
- CASE ưu tiên VIP trước Cần chăm sóc. Lưu kết quả vào #RFMAnswer để hai SELECT sau dùng đúng cùng một tập khách và chỉ số.

```sql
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
```

**Kiểm tra:** bảng chi tiết 19.119 khách; tổng CustomerCount của bảng nhóm cũng phải bằng 19.119. Recency nhỏ nghĩa là mua gần đây; Frequency lớn nghĩa là nhiều đơn; Monetary lớn nghĩa là tổng giá trị mua cao. Quy tắc CASE là quy tắc luyện tập do đề đặt, không phải chuẩn RFM duy nhất.

| Nhóm | Số khách đối chiếu |
|---|---:|
| Cần chăm sóc | 8.762 |
| Thông thường | 9.880 |
| VIP | 477 |

Tổng Frequency của bảng chi tiết bằng **31.465 đơn**. Monetary đã hiển thị được làm tròn theo từng khách; nếu muốn tổng tiền toàn bộ khách để đối soát, cộng Monetary gốc trong `#RFMAnswer` trước khi làm tròn.

<a id="bai-42"></a>

### Bài 42 — Cohort theo tháng mua đầu tiên

**Đề bài:**

- Tìm tháng mua đầu tiên từ **toàn bộ lịch sử** đơn đã giao. Chỉ chọn cohort có tháng mua đầu tiên trong năm 2024.
- ActivityMonth là ngày đầu tháng có đơn đã giao, chỉ quan sát đến hết **2024-12-31**.
- MonthIndex = DATEDIFF theo tháng từ CohortMonth đến ActivityMonth, bắt đầu bằng 0. Mỗi khách đếm một lần mỗi tháng hoạt động.
- Tính CohortSize, ActiveCustomers, RetentionRate = ActiveCustomers / CohortSize * 100.
- Tạo đủ ô CohortMonth–ActivityMonth từ tháng bắt đầu cohort đến tháng 12/2024. Ô đã quan sát nhưng không mua là 0; không tạo tháng tương lai sau 12/2024.

**Đầu ra:** CohortMonth, ActivityMonth, MonthIndex, CohortSize, ActiveCustomers, RetentionRate. Có thể thêm PIVOT theo MonthIndex. MonthIndex 0 phải đạt 100% mỗi cohort.

**Cách hiểu từng bước:**

1. FirstPurchase tìm ngày mua đầu trên toàn bộ lịch sử.
2. CohortCustomers chỉ chọn khách có lần đầu trong 2024 và gán tháng cohort.
3. CohortSizes giữ mẫu số cố định cho từng cohort.
4. CustomerActivity loại trùng khách trong mỗi tháng hoạt động; ActiveCounts đếm từng ô cohort-tháng.
5. CROSS JOIN cohort với lịch rồi lọc tháng hoạt động không trước cohort. LEFT JOIN ActiveCounts bổ sung ô không có người mua thành 0.

**Giải thích các bước:**

- CohortMonth là tháng mua đầu, ActivityMonth là tháng khách quay lại mua. CohortSize là số khách ban đầu và không giảm theo thời gian.
- DISTINCT khách-tháng ngăn một người có nhiều đơn bị đếm nhiều lần trong ActiveCustomers.
- Ghép cohort với lịch quan sát tạo đủ ô kể cả không mua. LEFT JOIN và COALESCE đưa các ô đó về 0; tháng sau 12/2024 không nằm trong lịch nên không bị hiểu nhầm là giữ chân 0%.

```sql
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
```

**Kiểm tra:** 78 dòng; MonthIndex 0 có ActiveCustomers = CohortSize và RetentionRate = 100.00. Cohort tháng 01 có 295 khách, tháng 02 có 265. Tháng tương lai chưa quan sát không được biểu diễn như một tỷ lệ 0%.

<a id="bai-43"></a>

### Bài 43 — Đối soát tiền bán hàng

**Đề bài:**

- Trên **toàn bộ lịch sử** đơn đã giao, SUM(LineTotal) theo SalesOrderID thành DetailRevenue.
- JOIN header; xuất HeaderRevenue = SubTotal, DetailRevenue và Difference = HeaderRevenue - DetailRevenue, giữ độ chính xác trước khi làm tròn.
- Đếm đơn có ABS(Difference) > 0.01, tìm chênh lệch tuyệt đối lớn nhất và tổng Difference.
- Kiểm tra TotalDue = SubTotal + TaxAmt + Freight, cũng dùng ngưỡng sai lệch 0.01.
- Giải thích vì sao SUM(TotalDue) không bằng SUM(LineTotal), và JOIN header/detail rồi SUM(SubTotal) có thể sai.

**Đầu ra:** bảng một dòng mỗi đơn và bảng tổng hợp lỗi. Header có thể dùng money với 4 chữ số thập phân, còn LineTotal có độ chính xác khác; không yêu cầu bằng nhau tuyệt đối đến mọi chữ số.

**Cách hiểu:** tổng hợp detail trước khi JOIN để bảng đối soát vẫn một dòng/đơn. LEFT JOIN giúp phát hiện cả trường hợp header không có detail. Không COALESCE doanh thu detail bị thiếu thành 0 trong bước kiểm tra, vì thiếu dữ liệu cần được đếm riêng.

Lưu vào bảng tạm `#OrderReconciliation` để trả cả bảng chi tiết và bảng tổng hợp. Chuyển money thành decimal trước phép trừ để giữ độ chính xác đối soát.

**Giải thích các bước:**

- Mỗi detail được cộng theo SalesOrderID trước, nên khi nối với header vẫn chỉ có một dòng mỗi đơn.
- Difference đo chênh tiền hàng; TotalDueDifference kiểm phương trình tiền hàng + thuế + vận chuyển. Hai phép kiểm có mục đích khác nhau.
- Đếm thiếu detail riêng, rồi so từng chênh lệch với 0.01. Tổng Difference nhỏ không đủ chứng minh mọi đơn đúng vì số dương/âm có thể bù nhau.

```sql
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
```

**Kiểm tra:** 31.465 đơn; RevenueMismatchOrders = 0; MaxAbsoluteDifference = 0.000050; TotalDifference = 0.004012. Tổng sai lệch có dấu không thay thế việc kiểm từng đơn vì sai lệch dương và âm có thể triệt tiêu. TotalDue bao gồm thuế/phí nên không kỳ vọng bằng LineTotal; SUM(SubTotal) trên JOIN detail thô bị lặp theo số mặt hàng.

## Nhóm G — DDL/DML trên bản sao

<a id="bai-44"></a>

### Bài 44 — CREATE, INSERT SELECT và ALTER

**Đề bài:**

Tạo `#ProductPractice`: ProductID INT PRIMARY KEY; ProductName NVARCHAR(50) NOT NULL; ListPrice DECIMAL(19,4) NOT NULL CHECK (ListPrice >= 0); Color NVARCHAR(15) NULL. INSERT đúng 20 sản phẩm đầu từ Production.Product theo ProductID tăng dần, ánh xạ Name → ProductName, chỉ rõ danh sách cột. ALTER thêm Note NVARCHAR(100) NULL. Kiểm tra đủ 20 dòng và kiểu dữ liệu phù hợp.

**Cách hiểu:** tạo bảng tạm có ràng buộc trước; sao chép 20 sản phẩm có ProductID nhỏ nhất; thêm cột Note bằng ALTER. Tên cột nguồn là Name nhưng được đưa vào cột đích ProductName theo danh sách ánh xạ của INSERT.

**Giải thích các bước:**

- CREATE TABLE định nghĩa kiểu và ràng buộc; INSERT SELECT đưa các cột nguồn vào các cột đích theo đúng thứ tự đã liệt kê.
- TOP (20) kèm ORDER BY ProductID chọn ổn định 20 mã nhỏ nhất; Name được ghi vào ProductName mà không sửa cột nguồn.
- GO sau ALTER kết thúc batch để SELECT kế tiếp thấy cột Note khi biên dịch. Bảng # vẫn còn vì GO không đóng phiên.

```sql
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
```

**Kiểm tra:** 20 dòng, Note đều NULL. PRIMARY KEY ngăn mã trùng; NOT NULL ngăn thiếu giá/tên; CHECK ngăn giá âm. Không cần IDENTITY vì đang giữ mã gốc từ dataset.

<a id="bai-45"></a>

### Bài 45 — UPDATE, DELETE và ROLLBACK

**Đề bài:**

Từ bảng tạm bài 44, lưu lại dữ liệu trước thay đổi. BEGIN TRANSACTION; chọn đúng 5 ProductID nhỏ nhất vào tập ID cố định; UPDATE Note = N'Đang thực hành' cho tập đó; DELETE đúng các ID đó; kiểm tra còn 15 dòng bên trong transaction. ROLLBACK; kiểm tra trở lại 20 dòng và Note trở lại giá trị cũ. Giải thích khi nào có thể rollback UPDATE/DELETE và tác dụng của COMMIT.

**Cách hiểu từng bước:**

1. Sao lưu toàn bộ bảng tạm vào #ProductBefore **trước transaction**, để bản sao còn sau ROLLBACK.
2. Chọn và lưu cố định 5 ID trước khi thay đổi. Không chọn lại TOP sau DELETE vì khi đó 5 ID nhỏ nhất đã là nhóm khác.
3. UPDATE ghi chú và DELETE chỉ trong #ProductPractice; xem kết quả trong transaction.
4. ROLLBACK khôi phục dữ liệu trước thay đổi. EXCEPT hai chiều kiểm tra không thừa, không thiếu, kể cả giá trị Note NULL.

Chạy bài 44 trước, cùng phiên. TRY/CATCH đảm bảo transaction được rollback nếu một câu trong khối TRY gặp lỗi khi chạy.

**Giải thích các bước:**

- Bản sao #ProductBefore và tập #TargetProducts được tạo trước transaction, nên vẫn còn để đối chiếu sau ROLLBACK.
- UPDATE/DELETE cùng dùng tập 5 ID đã giữ cố định. @@ROWCOUNT phải được đọc ngay sau câu thay đổi tương ứng.
- ROLLBACK hủy cả hai thay đổi. EXCEPT hai chiều kiểm tra không có dòng thừa, thiếu hoặc đổi giá trị; nếu đã COMMIT thì ROLLBACK chạy sau không tự hoàn tác được transaction đã kết thúc.

```sql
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
```

**Kiểm tra:** UpdatedRows = 5; bảng ghi chú có 5 dòng; DeletedRows = 5; RowsInsideTransaction = 15; RowsAfterRollback = 20; hai bảng EXCEPT đều 0 dòng. Note quay lại giá trị trước transaction.

**Giải thích transaction:** ROLLBACK hủy các thay đổi chưa commit trong transaction; COMMIT xác nhận chúng. Nếu thay ROLLBACK bằng COMMIT trong bài này, 5 dòng đã xóa sẽ không tự trở lại bằng một ROLLBACK chạy sau đó. Không cần môi trường cloud để dùng transaction. Bài nên chạy ở cửa sổ không có transaction khác đang mở để tránh lẫn phạm vi thực hành.

## Những lỗi cần nhớ khi tự viết lại

- WHERE lọc dòng, HAVING lọc nhóm; “từ 5 trở lên” dùng >= 5.
- MIN(LineTotal) là dòng tiền nhỏ nhất; tổng doanh thu sản phẩm cần SUM trước rồi mới so MIN giữa các sản phẩm.
- LEFT JOIN giữ phía trái, nhưng WHERE trên cột phía phải có thể loại các dòng không ghép được.
- Mỗi cấp độ cần đếm đúng khóa: đơn là SalesOrderID; dòng hàng là cặp SalesOrderID/SalesOrderDetailID; khách là CustomerID.
- SUM(DISTINCT SubTotal) không sửa đúng lỗi nhân tiền bởi JOIN vì hai đơn khác nhau có thể cùng giá trị.
- CTE chỉ có hiệu lực cho câu lệnh ngay sau nó; GO ngăn cách batch, không đóng kết nối và không xóa bảng tạm.
- Chỉ làm tròn khi trình bày; xếp hạng và so ngưỡng bằng giá trị gốc.

## Xác nhận kiểm tra

Ngày **02/11/2026**, toàn bộ **45 bài, gồm 63 bảng kết quả**, đã được thực thi thành công trên `AdventureWorks2025` của bạn, trong cùng kết nối để giữ các bảng tạm. Đã đối chiếu số dòng, doanh thu theo danh mục/tháng, công thức tiền dòng hàng, phân nhóm khách mới/quay lại, RFM, cohort và chênh lệch header/detail. Bài 45 đã khôi phục đủ 20 dòng và hai phép EXCEPT đều rỗng sau ROLLBACK. Cả 45 bài đã được kiểm tra có đầy đủ đề và ghi chú trên từng dòng SQL; nội dung code trong hai file Markdown và SQL khớp nhau.

Bảng tạm ở bài 41, 43, 44, 45 chỉ lưu kết quả thực hành trong tempdb. Các lời giải không UPDATE, DELETE hoặc thay đổi cấu trúc bảng nguồn AdventureWorks2025.
