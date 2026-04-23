USE Supermarket_db;
DROP TABLE IF EXISTS ORDERS;

CREATE TABLE ORDERS (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    Status VARCHAR(20),
    IsDeleted TINYINT(1) DEFAULT 0
) ENGINE=InnoDB;

-- 2. Dữ liệu mẫu
INSERT INTO ORDERS (CustomerName, OrderDate, TotalAmount, Status) VALUES
('Nguyễn Văn A', '2023-01-10', 500000, 'Completed'),
('Khách hàng vãng lai', '2023-02-15', 1200000, 'Canceled'),
('Trần Thị B', '2023-05-20', 300000, 'Canceled'),
('Lê Văn C', '2024-01-05', 850000, 'Completed');

-- 3. Thực hiện Soft Delete (đánh dấu đơn bị hủy)
UPDATE ORDERS
SET IsDeleted = 1
WHERE Status = 'Canceled';

-- 4. Truy vấn đơn hàng "còn hiệu lực" (không bị xóa mềm)
SELECT *
FROM ORDERS
WHERE IsDeleted = 0;

-- 5. Truy vấn đơn hàng hoàn thành (đúng nghiệp vụ + tối ưu)
SELECT *
FROM ORDERS
WHERE Status = 'Completed'
  AND IsDeleted = 0;

-- 6. (Khuyến nghị) Tạo index để tăng tốc truy vấn
CREATE INDEX idx_orders_status_deleted
ON ORDERS (Status, IsDeleted);

-- Giải pháp 1: Hard Delete (Xóa thật)
-- DELETE FROM ORDERS
-- WHERE Status = 'Canceled';
-- Xóa vĩnh viễn các đơn bị hủy khỏi database
-- ✔️ Giải pháp 2: Soft Delete (Xóa mềm)
-- UPDATE ORDERS
-- SET IsDeleted = 1
-- WHERE Status = 'Canceled';
-- Không xóa dữ liệu, chỉ đánh dấu là “đã xóa”

-- | Tiêu chí               | Hard Delete             | Soft Delete                |
-- | ---------------------- | ------------------------| ---------------------------|
-- |  Giải phóng dung lượng |  Tốt (xóa thật)         |  Không giảm nhiều          |
-- |  Tốc độ truy vấn       |  Nhanh hơn (ít dữ liệu) | Cần lọc thêm `IsDeleted`   |
-- |  Lịch sử kiểm toán     |  Mất hoàn toàn          |  Vẫn giữ đầy đủ            |
-- |  Khôi phục dữ liệu     |  Không thể              |  Có thể                    |
-- |  An toàn dữ liệu       |  Rủi ro cao             |  An toàn hơn               |
