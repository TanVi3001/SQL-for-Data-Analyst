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

### [03-Case-Study-AdventureWorks2025](./03-Case-Study-AdventureWorks2025)
- **File:** [`CASE_STUDY_ADVENTUREWORKS2025.sql`](./03-Case-Study-AdventureWorks2025/CASE_STUDY_ADVENTUREWORKS2025.sql) & [`TEST_FINAL_LeTanVi.sql`](./03-Case-Study-AdventureWorks2025/TEST_FINAL_LeTanVi.sql) (Bài thi Test Final)
- **Nội dung:**
  - **Case Study 1 (Sales):** Doanh thu theo vùng, Top 5 sản phẩm, đóng góp tỷ trọng theo Subcategory (nguyên lý 70%), khách hàng chi tiêu cao nhất từng tháng, tháng cao/thấp nhất, tỷ trọng & thứ hạng nhân viên bán hàng.
  - **Case Study 2 (HR):** Đếm nhân viên theo phòng ban, Top 5 nhân viên thâm niên cao nhất từng phòng ban, chức danh có nhiều/ít nhân viên nhất.

### [04-Class-Exercises-and-Tests](./04-Class-Exercises-and-Tests)
- Tổng hợp bài tập theo buổi học, bài tập ôn tập (`BTAP_ON.sql`), bài tập nâng cao (Window Functions, Supplier Quality, Inventory chưa bán) và bài kiểm tra (`SQL_Test_LeTanVi.sql`).

---

## 🛠️ Công cụ & Kỹ năng
- **Microsoft SQL Server & SSMS**
- **T-SQL:** Joins, CTEs, Subqueries, Window Functions, Cohort & RFM Analysis, Data Reconciliation, Transactions.
