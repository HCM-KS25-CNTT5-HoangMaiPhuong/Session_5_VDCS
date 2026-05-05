create table Drivers (
	driver_id int primary key,
    driver_name varchar(100),
    status enum('AVAILABLE','BANNED','BUSY'),
    trust_score int,
    distance_km float 
);

INSERT INTO Drivers (driver_id, driver_name, status, trust_score, distance_km) 
VALUES
-- Nhóm hợp lệ chuẩn
(1, 'Nguyen Van A', 'AVAILABLE', 95, 1.2),
(2, 'Tran Thi B', 'AVAILABLE', 88, 2.5),
(3, 'Le Van C', 'AVAILABLE', 82, 1.5),

-- Nhóm cùng khoảng cách (test tie-break trust_score)
(4, 'Pham Van D', 'AVAILABLE', 90, 1.5),
(5, 'Hoang Thi E', 'AVAILABLE', 85, 1.5),

-- Nhóm điểm thấp (phải bị loại nếu >= 80)
(6, 'Do Van F', 'AVAILABLE', 70, 0.8),
(7, 'Bui Thi G', 'AVAILABLE', 60, 1.0),

-- Nhóm trạng thái không hợp lệ
(8, 'Dang Van H', 'BUSY', 92, 0.5),
(9, 'Vo Thi I', 'BANNED', 99, 0.3),

-- Edge case
(10, 'Ly Van K', 'AVAILABLE', 80, 3.0),  -- vừa đủ điểm
(11, 'Ngo Thi L', 'AVAILABLE', 79, 0.7), -- thiếu 1 điểm

-- Case dữ liệu xấu (test hệ thống)
(12, 'Test Negative', 'AVAILABLE', -5, 0.4),
(13, 'Test Over', 'AVAILABLE', 120, 0.6);


select * from Drivers 
where status = 'AVAILABLE' and trust_score >=80
order by distance_km asc, trust_score desc


-- Input: min_trust_score (giá trị từ config / hệ thống)

-- Bước 1: Nếu không truyền (NULL) → dùng mặc định = 80
-- Bước 2: Nếu < 0 → set = 0 (chặn điểm âm gây sai logic)
-- Bước 3: Nếu > 100 → set = 100 (giới hạn domain hợp lệ)
-- Bước 4: Nếu hợp lệ → giữ nguyên

-- Mục đích:
-- Đảm bảo giá trị lọc luôn nằm trong khoảng 0–100
-- Tránh trường hợp trust_score âm làm lọc sai dữ liệu
-- Tăng độ ổn định trước khi thực thi query
