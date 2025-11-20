
CREATE DATABASE QLBAOHIEM;
GO

USE QLBAOHIEM;
GO


--BẢNG KHÁCH HÀNG

CREATE TABLE KHACHHANG (
    MaKhachHang INT PRIMARY KEY,
    TenKhachHang NVARCHAR(30) NOT NULL,
    DiaChi NVARCHAR(100),
    Sdt VARCHAR(20)
);


--BẢNG LOẠI BẢO HIỂM

CREATE TABLE LOAIBAOHIEM (
    MaLoaiBaoHiem INT PRIMARY KEY,
    TenBaoHiem NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(100)
);
-- BẢNG HỢP ĐỒNG BẢO HIỂM

CREATE TABLE HOPDONGBH (
    MaHopDongBH INT PRIMARY KEY,
    LoaiBaoHiem NVARCHAR(100),
    NgayKy DATE NOT NULL,
    MaKhachHang INT NOT NULL,
    MaLoaiBaoHiem INT NOT NULL,
    
    FOREIGN KEY (MaKhachHang) REFERENCES KHACHHANG(MaKhachHang),
    FOREIGN KEY (MaLoaiBaoHiem) REFERENCES LOAIBAOHIEM(MaLoaiBaoHiem)
);


-- BẢNG GIÁM ĐỊNH

CREATE TABLE GIAMDINH (
    MaGiamDinh INT PRIMARY KEY,
    NgayGiamDinh DATE NOT NULL,
    KetQua NVARCHAR(100),
    MaHopDongBH INT NOT NULL,
    
    FOREIGN KEY (MaHopDongBH) REFERENCES HOPDONGBH(MaHopDongBH)
);


-- BẢNG CHI TRẢ BẢO HIỂM

CREATE TABLE CHITRABH (
    MaChiTra INT PRIMARY KEY,
    SoTienChiTra DECIMAL(18,2) NOT NULL,
    NgayChiTra DATE NOT NULL,
    MaHopDongBH INT NOT NULL,
    
    FOREIGN KEY (MaHopDongBH) REFERENCES HOPDONGBH(MaHopDongBH)
);


-- Chèn dữ liệu vào KHACHHANG
INSERT INTO KHACHHANG (MaKhachHang, TenKhachHang, DiaChi, Sdt) VALUES
(101, N'Nguyễn Đăng Quang', N'123 Hưng Yên', '090111222'),
(102, N'Đỗ Trung Kiên ', N'234 Quảng Ninh', '0919334455'),
(103, N'Đinh Mạnh Tú', N'345 Hà Nội ', '090173937'),
(104, N'Trần Minh Quân', N'456 Hà Nội', '0919936582'),
(105, N'hà Minh Quân', N'567 Hà Nội', '0987665544');

-- Chèn dữ liệu vào LOAIBAOHIEM
INSERT INTO LOAIBAOHIEM (MaLoaiBaoHiem, TenBaoHiem, MoTa) VALUES
(201, N'Nhân thọ', N'BH bảo vệ tính mạng và tuổi thọ'),
(202, N'sức khỏe', N'BH chi phí khám chữa bệnh'),
(203, N'phi Nhân thọ', N'BH cho tài sản, trắc nghiệm và rủi ro phi con người'),
(204, N'Nhân thọ', N'BH bảo vệ tính mạng và tuổi thọ'),
(205, N'sức khỏe', N'BH chi phí khám chữa bệnh');

-- Chèn dữ liệu vào HOPDONGBH
INSERT INTO HOPDONGBH (MaHopDongBH, LoaiBaoHiem, NgayKy, MaKhachHang, MaLoaiBaoHiem) VALUES
(301, N'Nhân thọ ', '2023-07-10', 101, 201),
(302, N'sức khỏe', '2024-02-11', 102, 202),
(303, N'phi Nhân thọ', '2025-03-20', 103, 203),
(304, N'Nhân thọ', '2024-03-24', 104, 204),
(305, N'sức khỏe', '2023-05-01', 105, 205);

-- Chèn dữ liệu vào GIAMDINH
INSERT INTO GIAMDINH (MaGiamDinh, NgayGiamDinh, KetQua, MaHopDongBH) VALUES
(401, '2024-07-10', N'Đã duyệt chi trả', 301),
(402, '2025-02-11', N'Đã duyệt chi trả', 302),
(403, '2026-03-20', N'Từ chối', 303),
(404, '2025-03-24', N'Đã duyệt chi trả', 304),
(405, '2024-05-01', N'Đã duyệt chi trả', 305);

-- Chèn dữ liệu vào CHITRABH
INSERT INTO CHITRABH (MaChiTra, SoTienChiTra, NgayChiTra, MaHopDongBH) VALUES
(501, 15000000.00, '2024-07-11', 301),
(502, 5000000.00, '2025-02-12', 302),
(503, 15000000.00, '2026-03-21', 303),
(504, 5000000.00, '2025-03-25', 304),
(505, 50000000.00, '2024-05-02', 305);

-- tạo chỉ mục
CREATE NONCLUSTERED INDEX IX_KH_TenKhachHang 
ON KHACHHANG (TenKhachHang);

-- views
CREATE VIEW VW_ChiTietChiTra AS
SELECT
    C.MaChiTra, C.SoTienChiTra, C.NgayChiTra,
    H.MaHopDongBH, H.LoaiBaoHiem, H.NgayKy,
    K.TenKhachHang, K.Sdt
FROM
    CHITRABH C
    JOIN HOPDONGBH H ON C.MaHopDongBH = H.MaHopDongBH
    JOIN KHACHHANG K ON H.MaKhachHang = K.MaKhachHang;

-- thủ tục 
CREATE PROCEDURE SP_TongTienChiTraTheoKhachHang (
    @MaKH_input INT
)
AS
BEGIN
    SELECT
        K.TenKhachHang,
        SUM(C.SoTienChiTra) AS TongChiTra
    FROM
        KHACHHANG K
        JOIN HOPDONGBH H ON K.MaKhachHang = H.MaKhachHang
        JOIN CHITRABH C ON H.MaHopDongBH = C.MaHopDongBH
    WHERE
        K.MaKhachHang = @MaKH_input
    GROUP BY K.TenKhachHang;
END

-- hàm người dùng định nghĩa
CREATE FUNCTION FN_CheckKetQuaGiamDinh (@MaHD_input INT)
RETURNS NVARCHAR(100)
AS
BEGIN
    DECLARE @KetQuaMoiNhat NVARCHAR(100);

    SELECT TOP 1 @KetQuaMoiNhat = KetQua
    FROM GIAMDINH
    WHERE MaHopDongBH = @MaHD_input
    ORDER BY NgayGiamDinh DESC;

    RETURN ISNULL(@KetQuaMoiNhat, N'Chưa giám định');
END

--câu lệnh tạo trigger
CREATE TRIGGER TR_CapNhatLoaiBaoHiem
ON HOPDONGBH
AFTER INSERT
AS
BEGIN
    UPDATE H
    SET H.LoaiBaoHiem = L.TenBaoHiem
    FROM HOPDONGBH H
    JOIN inserted I ON H.MaHopDongBH = I.MaHopDongBH
    JOIN LOAIBAOHIEM L ON I.MaLoaiBaoHiem = L.MaLoaiBaoHiem
END

--Câu lệnh gọi trigger
INSERT INTO HOPDONGBH (MaHopDongBH, NgayKy, MaKhachHang, MaLoaiBaoHiem) 
VALUES (306, '2025-11-17', 105, 201);

--Kết quả của trigger:
SELECT MaHopDongBH, NgayKy, MaKhachHang, MaLoaiBaoHiem, LoaiBaoHiem
FROM HOPDONGBH
WHERE MaHopDongBH = 306;

-- tạo roles
CREATE ROLE R_KETOAN;
CREATE ROLE R_GIAMDINH;
CREATE ROLE R_BAOCAO;




--Quyền cho R_KETOAN 
GRANT SELECT, INSERT, UPDATE ON dbo.CHITRABH TO R_KETOAN;
GRANT SELECT ON dbo.HOPDONGBH TO R_KETOAN;

--Quyền cho R_GIAMDINH 
GRANT SELECT, INSERT ON dbo.GIAMDINH TO R_GIAMDINH;
GRANT SELECT ON dbo.HOPDONGBH TO R_GIAMDINH;

--Quyền cho R_BAOCAO 
GRANT SELECT ON SCHEMA::dbo TO R_BAOCAO;

-- view che số điện thoại 
CREATE VIEW VW_KHACHHANG_MASKED AS 
SELECT 
    MaKhachHang,
    TenKhachHang,
    LEFT(Sdt, 3) + '****' + RIGHT(Sdt, 2) AS SdtMasked
FROM KHACHHANG;

-- vd bảo mật view 
GRANT SELECT ON VW_ChiTietChiTra TO R_BAOCAO;

-- Restore full
BACKUP DATABASE qlbaohiem
TO DISK = 'D:\backup\qlbaohiem_full.bak';

-- Ví dụ tạo Index cho việc báo cáo theo ngày ký
CREATE NONCLUSTERED INDEX IX_HD_NgayKy
ON HOPDONGBH (NgayKy); 

-- Ví dụ tạo Index cho việc báo cáo chi trả theo ngày
CREATE NONCLUSTERED INDEX IX_CT_NgayChiTra
ON CHITRABH (NgayChiTra);

-- cập nhật hệ thống
UPDATE STATISTICS KHACHHANG;


