# SQL for Data Analyst (SQL Server / T-SQL) 🗄️

Tổng hợp bộ bài tập thực hành, Case Study phân tích dữ liệu kinh doanh & nhân sự, cùng hệ thống truy vấn **T-SQL** trên cơ sở dữ liệu **AdventureWorks2025**.

- **Tác giả:** Lê Tấn Vĩ
- **GitHub:** [@TanVi3001](https://github.com/TanVi3001)
- **Hệ quản trị CSDL:** Microsoft SQL Server (SSMS / T-SQL)

---

## 📁 Cấu trúc Repository

```text
SQL-for-Data-Analyst/
├── 01-Database/
│   └── AdventureWorks2025.bak
├── 02-45-SQL-Practice-Exercises/
│   ├── BAI_TAP_THUC_HANH_SQL.md
│   ├── DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md
│   └── DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.sql
├── 03-Case-Study-AdventureWorks2025/
│   ├── CASE_STUDY_ADVENTUREWORKS2025.sql
│   └── TEST_FINAL_LeTanVi.sql
├── 04-Class-Exercises-and-Tests/
│   ├── BTAP_ON.sql
│   └── Btap/
│       ├── 24_10_2026.sql
│       ├── BTVN23_10_2026.sql
│       ├── BTapNangCao29102026.sql
│       ├── BaiTapWindowFunction30102026.sql
│       ├── Buoi_2.sql
│       ├── Buoi3_Lession3.sql
│       ├── Buoi4.sql
│       ├── Buoi5SQL.sql
│       ├── Buoi6SQL.sql
│       ├── Buoi7SQL.sql
│       ├── SQL_Buoi2_LTVaTH.sql
│       └── SQL_Test_LeTanVi.sql
├── assets/charts/
├── visualize_adventureworks.py
├── .gitignore
└── README.md
```

---

## 📌 Chi tiết từng phần

### [01-Database](./01-Database)
- **File:** `AdventureWorks2025.bak` (~47.9 MB)
- **Hướng dẫn sử dụng:**
  1. Mở **SQL Server Management Studio (SSMS)**.
  2. Chuột phải vào **Databases** → **Restore Database...** → Chọn **Device** → Trỏ tới `01-Database/AdventureWorks2025.bak`.
  3. Sau khi restore xong, chạy kiểm tra nhanh:
     ```sql
     USE AdventureWorks2025;
     GO
     SELECT MIN(OrderDate) AS FirstOrderDate, MAX(OrderDate) AS LastOrderDate, COUNT(*) AS OrderCount
     FROM Sales.SalesOrderHeader;
     ```
  *(Lưu ý: File `.mdf` và `.ldf` được loại trừ qua `.gitignore` do giới hạn dung lượng của GitHub; chỉ cần file `.bak` là đủ để khôi phục toàn bộ database).*

![Biểu đồ đối chiếu đơn đã giao và số khách theo phạm vi](./assets/charts/01-data-coverage.png)

**Phạm vi dữ liệu.** Đáp án bài 11, 12, 17 và 33 ghi nhận **31.465 đơn đã giao** toàn kỳ và **14.244 đơn** trong năm 2024, tương đương **45,3%** toàn kỳ. Có **19.820 hồ sơ khách**, trong đó **19.119 khách đã từng đặt đơn** và **11.145 khách mua trong năm 2024**. Kỳ 2022 và 2025 chỉ có dữ liệu một phần năm, vì vậy cần chọn các khoảng thời gian tương đương khi so sánh.

### [02-45-SQL-Practice-Exercises](./02-45-SQL-Practice-Exercises)
Bộ **45 bài tập T-SQL thực hành** từ cơ bản đến nâng cao trên `AdventureWorks2025`:
- [`BAI_TAP_THUC_HANH_SQL.md`](./02-45-SQL-Practice-Exercises/BAI_TAP_THUC_HANH_SQL.md): Đề bài, bản đồ bảng/cột, gợi ý và mốc kết quả đối chiếu.
- [`DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md`](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md): Đáp án đầy đủ kèm giải thích từng bước và từng dòng code.
- [`DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.sql`](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.sql): Script SQL chạy trực tiếp trên SSMS.
- **Các nhóm kỹ năng bao phủ:**
  - **Nhóm A:** `SELECT`, `WHERE`, `LIKE`, `NULL` (`COALESCE`), `ORDER BY`, `TOP`, `CASE WHEN`.
  - **Nhóm B:** `Aggregate Functions`, `GROUP BY`, `HAVING`, tổng hợp có điều kiện (`SUM(CASE ...)`).
  - **Nhóm C:** `INNER JOIN`, `LEFT JOIN`, xử lý bản ghi chưa có quan hệ.
  - **Nhóm D:** `Subquery`, `Correlated Subquery`, `EXISTS` / `NOT EXISTS`, `UNION` / `UNION ALL`.
  - **Nhóm E:** Hàm ngày (`DATEDIFF`, `DATEFROMPARTS`), `CTE`, `Window Functions` (`ROW_NUMBER`, `DENSE_RANK`, `SUM OVER`, `LAG`).
  - **Nhóm F (Mini Projects):** Báo cáo kinh doanh năm, Phân tích Khách mới & Khách quay lại, **RFM Segmentation**, **Cohort Retention Analysis**, Đối soát doanh thu Header vs Detail.
  - **Nhóm G:** `DDL/DML` (`CREATE`, `INSERT SELECT`, `ALTER`, `UPDATE`, `DELETE`, `TRANSACTION / ROLLBACK`).

![Biểu đồ donut khách mới và quay lại cùng biểu đồ cột phân khúc RFM](./assets/charts/02-customer-and-rfm.png)

**Khách hàng và RFM.** Tháng 01/2024 có **295 khách mới (73,75%)** và **105 khách quay lại (26,25%)**. RFM dùng mốc và quy tắc riêng của bài 41. Trong **19.119 khách** được phân nhóm, có **477 VIP (2,5%)** và **8.762 khách cần chăm sóc (45,8%)**. Tỷ lệ khách quay lại trong donut dùng mẫu số là khách mua trong tháng, còn tỷ lệ giữ chân cohort dùng quy mô của nhóm khách ở tháng mua đầu tiên.

#### Bộ biểu đồ cho 45 bài SQL

Bảy cụm dưới đây bao phủ các nhóm A–G, mỗi cụm có hai góc nhìn và liên kết tới câu tương ứng. Các số lấy từ phần đối chiếu trong đáp án hoặc được tính từ những mốc đó. [Xem mã nguồn Matplotlib](./visualize_adventureworks.py).

**A · SELECT, WHERE, NULL và TOP** · [Bài 02–08](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-02)

![Nhóm A, số sản phẩm qua từng điều kiện và biểu đồ điểm cho năm mã đồng giá](./assets/charts/exercises-a-select-filter.png)

Bộ lọc bài 03 trả **61 trên 504 sản phẩm**. Có **248 mã thiếu màu** và **200 mã chưa có giá bán**. Hai điều kiện này có thể giao nhau. Năm mã **749–753** đều có giá **3.578,27**, nên thứ tự phụ theo `ProductID` giúp `TOP (5)` cho kết quả xác định khi đồng giá.

**B · COUNT, GROUP BY và HAVING** · [Bài 10–14](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-10)

![Nhóm B, cột chồng giá trị NULL và số khách vượt ngưỡng doanh thu](./assets/charts/exercises-b-aggregate-having.png)

`COUNT(*)` đếm **504 sản phẩm**, trong khi `COUNT(Color)` đếm **256** và `COUNT(ProductSubcategoryID)` đếm **295** vì hai cột có số dòng `NULL` khác nhau. Sau khi tổng hợp tiền hàng theo khách, `HAVING` giữ **139 trong 11.145 khách mua năm 2024 (1,25%)** với doanh thu từ 100.000 trở lên.

**C · JOIN, cấp dữ liệu và khách không có đơn** · [Bài 16–22](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-16)

![Nhóm C, cấp đơn hàng, dòng chi tiết, số lượng bán và cơ cấu lịch sử mua của khách](./assets/charts/exercises-c-join-grain.png)

**14.244 đơn**, **56.721 dòng chi tiết** và **131.936 đơn vị hàng** là ba chỉ số khác nhau. Sau khi nối cấp đơn với chi tiết, một `SalesOrderID` có thể xuất hiện nhiều lần. Trong **8.675 khách không mua năm 2024**, có **7.974 khách từng mua ngoài năm 2024** và **701 khách chưa từng mua**.

**D · Subquery, EXISTS và UNION ALL** · [Bài 25–31](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-25)

![Nhóm D, hai điều kiện so giá và biểu đồ lollipop số khách theo năm](./assets/charts/exercises-d-subqueries-and-sets.png)

So giá với trung bình toàn bộ sản phẩm có giá dương trả **112 mã**, còn so với trung bình của danh mục con trả **116 mã**. Hai kết quả dùng tập tham chiếu khác nhau, nên chênh lệch số dòng chưa cho biết chính xác mã nào thay đổi. Bài 27 cho thấy **5.796 khách mua Bikes** năm 2024. Bài 31 có **3.155 khách năm 2023** và **11.145 khách năm 2024**, ghép bằng `UNION ALL` thành **14.300 dòng**. Để biết số khách mua cả hai năm, lấy số đó trừ số dòng từ `UNION`.

**E · Window functions và báo cáo theo tháng** · [Bài 35–38](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-35)

![Nhóm E, dải tháng có kỳ so sánh của LAG và lưới bố cục Pivot](./assets/charts/exercises-e-window-and-pivot.png)

Tháng 01 có `PreviousRevenue = NULL`. Từ tháng 02 mới có kỳ trước để tính tăng trưởng. Doanh thu lũy kế cuối năm đạt **43.671.889,50**. Lưới bên phải minh họa bố cục **10 vùng × 12 tháng** của bài 38. Màu ô chỉ đánh dấu vị trí, không mã hóa doanh thu từng ô.

**F · Cohort và đối soát Header–Detail** · [Bài 42–43](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-42)

![Nhóm F, quy mô hai cohort và khoảng cách tới ngưỡng đối soát trên thang log](./assets/charts/exercises-f-cohort-and-reconciliation.png)

Cohort tháng 01 có **295 khách** và cohort tháng 02 có **265 khách**. Đây là mẫu số để tính retention cho từng cohort. Khi so tiền hàng ở cấp đơn, **0 trên 31.465 đơn** vượt ngưỡng **0,01**. Chênh lệch tuyệt đối lớn nhất là **0,000050**, bằng **0,5%** ngưỡng đối soát.

**G · DDL, DML và ROLLBACK** · [Bài 44–45](./02-45-SQL-Practice-Exercises/DAP_AN_45_BAI_SQL_ADVENTUREWORKS2025.md#bai-44)

![Nhóm G, đường bậc thang theo dõi số dòng và biểu đồ tác động của transaction](./assets/charts/exercises-g-transaction.png)

Bảng tạm bắt đầu với **20 dòng**. `UPDATE` đổi ghi chú của **5 dòng** và `DELETE` làm bảng còn **15 dòng** trong transaction. Sau `ROLLBACK`, bảng có lại **20 dòng** và cả hai phép `EXCEPT` đều trả **0 dòng khác biệt**.

### [03-Case-Study-AdventureWorks2025](./03-Case-Study-AdventureWorks2025)
- **File:** [`CASE_STUDY_ADVENTUREWORKS2025.sql`](./03-Case-Study-AdventureWorks2025/CASE_STUDY_ADVENTUREWORKS2025.sql) & [`TEST_FINAL_LeTanVi.sql`](./03-Case-Study-AdventureWorks2025/TEST_FINAL_LeTanVi.sql) (Bài thi Test Final)
- **Nội dung:**
  - **Case Study 1 (Sales):** Doanh thu theo vùng, Top 5 sản phẩm, đóng góp tỷ trọng theo Subcategory (nguyên lý 70%), khách hàng chi tiêu cao nhất từng tháng, tháng cao/thấp nhất, tỷ trọng & thứ hạng nhân viên bán hàng.
  - **Case Study 2 (HR):** Đếm nhân viên theo phòng ban, Top 5 nhân viên thâm niên cao nhất từng phòng ban, chức danh có nhiều/ít nhân viên nhất.

![Biểu đồ cột doanh thu và đường tỷ trọng lũy kế theo danh mục chính](./assets/charts/03-sales-category-mix.png)

**Doanh thu và mức tập trung.** Lấy năm 2024 làm kỳ phân tích vì backup có đủ 12 tháng của năm này. Theo bài 12 và 23, tổng doanh thu tiền hàng là **43,67 triệu**. Bikes đóng góp **36,31 triệu (83,15%)**, tự vượt ngưỡng 70% khi xét theo **danh mục chính**. Câu 2.2 của case study xét **danh mục con**, nên cần chạy truy vấn riêng để xác định nhóm nào đưa tỷ trọng lũy kế qua 70%.

Script case study dùng mốc đề bài **2013**. Phần ghi chú trong SQL cho biết dữ liệu đơn từ **30/05/2022 đến 29/06/2025**. Chế độ truy vấn của Python dùng năm 2024 mặc định để vẽ doanh thu theo tháng, vùng, top sản phẩm và Pareto danh mục con. Chế độ này cũng tạo biểu đồ quy mô phòng ban và chức danh từ hồ sơ đang hoạt động.

### [04-Class-Exercises-and-Tests](./04-Class-Exercises-and-Tests)
- Tổng hợp bài tập theo buổi học, bài tập ôn tập (`BTAP_ON.sql`), bài tập nâng cao (Window Functions, Supplier Quality, Inventory chưa bán) và bài kiểm tra (`SQL_Test_LeTanVi.sql`).

![Biểu đồ cột về giá bán và các chỉ tiêu kiểm tra danh mục sản phẩm](./assets/charts/04-catalog-checks.png)

**Kiểm tra danh mục.** Trong **504 mã sản phẩm**, **200 mã chưa có giá bán**, **209 mã thiếu danh mục con** và **238 mã chưa từng xuất hiện trong đơn đã giao** theo mốc đáp án bài 8, 19 và 22. Ba điều kiện có thể giao nhau. Khi viết truy vấn tồn kho chưa bán, kiểm tra lại điều kiện đơn hợp lệ và dùng `NOT EXISTS` để giữ đúng cấp một dòng trên mỗi mã sản phẩm.

---


## Tạo biểu đồ với Python

[visualize_adventureworks.py](./visualize_adventureworks.py) dùng Matplotlib để tạo 11 ảnh, gồm 7 cụm cho bộ 45 bài, từ các số đối chiếu được ghi trong đáp án. Chạy ở thư mục gốc của repo.

```powershell
python -m pip install matplotlib
python visualize_adventureworks.py
```

Sau khi restore backup vào SQL Server, dùng chế độ `--live` để chạy các truy vấn chỉ đọc và tạo thêm bốn ảnh từ dữ liệu truy vấn. Mặc định dùng năm 2024. Đổi `Server` theo tên instance trên máy.

```powershell
python -m pip install pyodbc
$env:ADVENTUREWORKS_ODBC = 'Driver={ODBC Driver 18 for SQL Server};Server=localhost;Database=AdventureWorks2025;Trusted_Connection=yes;Encrypt=yes;TrustServerCertificate=yes;'
python visualize_adventureworks.py --live --year 2024
```

Có thể dùng `--out` để chọn thư mục ảnh. Heatmap tính số khách mua lại chia cho quy mô cohort gốc, đếm mỗi khách tối đa một lần trong mỗi tháng. Ô đã quan sát mà không có khách mua lại mang giá trị 0%, ô ngoài kỳ quan sát được để trống. Các ảnh trong README dùng mốc đáp án. Kết quả chi tiết của chế độ SQL Server cần được tạo trên máy có database đã restore.

---

## 🛠️ Công cụ & Kỹ năng
- **Microsoft SQL Server & SSMS**
- **Python & Matplotlib:** biểu đồ cột, donut, đường tỷ trọng lũy kế, Pareto, heatmap và lollipop.
- **T-SQL:** Joins, CTEs, Subqueries, Window Functions, Cohort & RFM Analysis, Data Reconciliation, Transactions.
