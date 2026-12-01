-- SQL Statement Fundamentals --  -- CHÚNG TA CÓ THỂ THỰC HÀNH THÊM TRÊN databricks community edition để thực hành trên đó thêmd
-- Làm quen với các bảng này
-- SalesOrderHeader: Thông tin chung của đơn hàng
-- SalesOrderDetail: Chi tiết đơn hàng
-- Product: Sản phẩm
-- ProductSubCategory: Danh mục phụ sản phẩm
-- ProductCategory: Danh mục sản phẩm
-- --> GIẢI THÍCH CHI TIẾT

-- (1): Bảng này chứa các thông tin tổng quan của một hóa đơn như số hóa đơn, ngày đặt hàng, khách hàng, tổng tiền, trạng thái thanh toán.
-- (2): Bảng này chứa thông tin cụ thể của từng mặt hàng nằm trong hóa đơn đó, bao gồm mã sản phẩm, số lượng mua, đơn giá, số tiền chiết khấu.
-- (3): Bảng chứa thông tin gốc của các mặt hàng như tên sản phẩm, mã vạch, giá vốn, giá bán lẻ, màu sắc, kích cỡ.
-- (4): Đây là cấp phân loại nhỏ hơn của sản phẩm. Ví dụ: Nếu danh mục chính là Xe đạp, thì danh mục phụ có thể là Xe đạp địa hình, Xe đạp đua.
-- (5): Đây là cấp phân loại lớn nhất, bao trùm lên danh mục phụ. Ví dụ: Quần áo, Linh kiện, Xe đạp.

-- Chạy câu Query ở business cũng rất tốn thời gian, mỗi câu truy vấn sẽ tốn 1 lượng chi phí nhất định tuỳ thuộc vào số cột cần truy vấn và số lượng dòng có trong data
-- Không nên sài Select * trong doanh nghiệp vì tốn khá nhiều chi phí cho câu query, chỉ select * khi và chỉ khi chúng ta muốn có cái nhìn tổng quan về data
 
-- ================================================================================================================ --
-- Nên xử lý data ở dạng NULL rồi mới query và tính toán chi tiết trên câu Query, lúc đó mới tối ưu
select * from Sales.SalesOrderHeader

select SalesOrderID, CustomerId, TotalDue *1.1 as TotalDueCustom
from Sales.SalesOrderHeader
where TotalDue % 2 <> 0;


-- ======================================================================================================================================== --
-- operator --
-- + Các phép tính logic hoạt động theo thứ tự từ trên xuống dưới, từ trái qua phải -- 
-- + Nếu muốn ưu tiên thì gom nhóm và đặt trong dấu ngoặc tròn --