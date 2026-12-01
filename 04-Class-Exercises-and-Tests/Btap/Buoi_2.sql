-- =============================================
-- BÀI TẬP BUỔI 2
-- Database: HocSQL_Buoi2
-- KHÔNG ĐỘNG VÀO database US_Accidents_DW
-- =============================================

-- Tạo database riêng (chỉ chạy 1 lần)
CREATE DATABASE HocSQL_DATAVTI;
GO

-- Chuyển sang database mới
USE HocSQL_DATAVTI;
GO

-- Tạo bảng nhanvien1
CREATE TABLE nhanvien1(
    id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100),
    age INT,
    department VARCHAR(50)
);
GO

-- Insert dữ liệu
INSERT INTO nhanvien1(name, age, department) VALUES('Nguyen Van A', 30, 'IT');
INSERT INTO nhanvien1(name, age, department) VALUES('Tran Thi B', 25, 'HR');
GO

-- Xem kết quả
SELECT * FROM nhanvien1;
GO
