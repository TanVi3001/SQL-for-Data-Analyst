insert into dbo.nhanvien1 values ('Le Tan Vi', 20, 'PM')
-- DDL

select * FROM NHANVIEN1
select * from dbo.khachhang
CREATE TABLE KHACHHANG
(
   MAKH INT primary key,
   TENKH VARCHAR(50)

)
-- =================================== --
-- Cau lenh insert
INSERT INTO dbo.KHACHHANG 
VALUES
    (1,'ThangHN', '0909XXXXXX' ),
    (2,'KhangTT', '0909XXXXXX'),
    (3,'ThangHN', '0909XXXXXX' ),
    (4,'KhangTT', '0909XXXXXX');


-- Cách thêm trực tiếp luôn
INSERT INTO dbo.KHACHHANG (TenKH, MaKH)
SELECT 'KhoiLM' AS TenKH, 5 AS MaKH
    UNION
SELECT 'VangNT' AS TenKH, 6 AS MaKH

-- ============================== --
-- Cau lenh delete
alter table dbo.khachhang
drop column sdt

-- =============================== --
-- Cau lenh alter add 
alter table dbo.khachhang
add sdt varchar(10)

-- ================================ --
-- Câu lệnh update --
update dbo.khachhang
set tenkh = 'Le Tan Teo'
-- where tenkh = 'ThangHN' (Nếu ko có dòng này thì có bao nhiêu tên khách hàng nó sẽ update toàn bộ --> Điều này rất nguy hiểm, chỉ có cloud mới rollback lại được)

-- ================================ --
-- Cau lenh delete
DELETE from dbo.khachhang
where makh = '1'

-- Cau lenh trunncate
-- Giống so với delete ko có where. Xoá dữ liệu của bảng đó, nhưng vẫn giữ lại cấu trúc của cột: Tên, kiểu dữ liệu, ràng buộc của cột 
TRUNCATE TABLE dbo.KHACHHANG




select * from KHACHHANG