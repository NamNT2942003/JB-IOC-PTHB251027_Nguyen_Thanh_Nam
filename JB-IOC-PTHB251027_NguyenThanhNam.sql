DROP SCHEMA IF EXISTS exam CASCADE;
CREATE SCHEMA exam;
SET search_path to exam;


CREATE TABLE Customer(
     customer_id         VARCHAR(5)    PRIMARY KEY  NOT NULL ,
     customer_full_name  VARCHAR(100)               NOT NULL,
     customer_email      VARCHAR(100)  UNIQUE       NOT NULL,
     customer_phone      VARCHAR(15)                NOT NULL,
     customer_address    VARCHAR(255)               NOT NULL
);
CREATE TABLE Room(
     room_id     VARCHAR(5)   PRIMARY KEY  NOT NULL,
     room_type   VARCHAR(50)               NOT NULL,
     room_price  DECIMAL(10, 2)            NOT NULL,
     room_status VARCHAR(20)               NOT NULL,
     room_area   INT
 );
CREATE TABLE Booking(
    booking_id       SERIAL PRIMARY KEY  NOT NULL ,
    customer_id      VARCHAR(5) NOT NULL REFERENCES Customer(customer_id),
    room_id          VARCHAR(5) NOT NULL REFERENCES Room(room_id),
    check_in_date    DATE NOT NULL,
    check_out_date   DATE NOT NULL,
    total_amount     DECIMAL(10, 2)
);
CREATE TABLE Payment(
    payment_id       SERIAL PRIMARY KEY  NOT NULL ,
    booking_id       INT NOT NULL  REFERENCES Booking(booking_id),
    payment_method   VARCHAR(50) NOT NULL,
    payment_date     DATE NOT NULL ,
    payment_amount   DECIMAL(10, 2) NOT NULL
);
INSERT INTO Customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address) VALUES
('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');

INSERT INTO Room(room_id, room_type, room_price, room_status, room_area) VALUES
('R001','Single','100.0','Available',25),
('R002','Double','150.0','Booked',40),
('R003','Suite','250.0','Available',60),
('R004','Single','120.0','Booked',30),
('R005','Double','160.0','Available',35);

INSERT INTO Booking(customer_id, room_id, check_in_date, check_out_date, total_amount) VALUES
('C001','R001','2025-03-01','2025-03-05',400.0),
('C002','R002','2025-03-02','2025-03-06',600.0),
('C003','R003','2025-03-03','2025-03-07',1000.0),
('C004','R004','2025-03-04','2025-03-08',480.0),
('C005', 'R005', '2025-03-05', '2025-03-09', 800.0);

INSERT INTO Payment(booking_id, payment_method, payment_date, payment_amount) VALUES
('1','Cash','2025-03-05',400.0),
('2','Credit Card','2025-03-06',600.0),
('3','Bank Transfer','2025-03-07',1000.0),
('4','Cash','2025-03-08',480.0),
('5','Credit Card','2025-03-09',800.0);


--3  Viết câu lệnh UPDATE để cập nhật lại total_amount trong bảng Booking theo công thức: total_amount = room_price * (số ngày lưu trú).
UPDATE Booking as b
SET total_amount = r.room_price * (b.check_out_date - b.check_in_date)
FROM room as r
WHERE r.room_status = 'Booked' AND r.room_id = b.room_id and check_in_date < current_date;

--4  Viết câu lệnh DELETE để xóa các thanh toán trong bảng Payment nếu:
 --Phương thức thanh toán (payment_method) là "Cash".
 -- Và tổng tiền thanh toán (payment_amount) nhỏ hơn 500.
DELETE FROM Payment WHERE payment_method = 'Cash' AND payment_amount < 500;

--5 Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địa chỉ được sắp xếp theo họ tên khách hàng tăng dần.
SELECT c.customer_id, c.customer_full_name, c.customer_email, c.customer_phone, c.customer_address
FROM Customer c
ORDER BY c.customer_full_name ;

--6 Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diện tích phòng, sắp xếp theo giá phòng giảm dần.
SELECT r.room_id, r.room_type, r.room_price, r.room_area
FROM Room r
ORDER BY r.room_price DESC;

--7 Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
SELECT c.customer_id,c.customer_full_name,r.room_id,b.check_in_date,b.check_out_date
         FROM Customer c join Booking b on b.customer_id = c.customer_id
                         join Room    r on b.room_id = r.room_id;

--8 Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng,
-- họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán giảm dần.
SELECT c.customer_id,c.customer_full_name,p.payment_method,p.payment_amount
FROM Customer c join Booking b on b.customer_id = c.customer_id
                join Room    r on b.room_id = r.room_id
                join Payment p on b.booking_id = p.booking_id
ORDER BY p.payment_amount DESC;

--9 Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếp theo tên khách hàng.
SELECT c.customer_id, c.customer_full_name, c.customer_email, c.customer_phone, c.customer_address
FROM Customer c
ORDER BY c.customer_full_name
LIMIT 3 OFFSET 1;

--10  Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toán trên 1000,
-- gồm mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.
SELECT c.customer_id,c.customer_full_name,count(b.room_id) as number_of_booking_room
FROM Customer c join Booking b on b.customer_id = c.customer_id
GROUP BY c.customer_id,c.customer_full_name
HAVING count(b.room_id) >= 2 AND  sum(b.total_amount) > 1000;

--11  Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 và có ít nhất 3 khách hàng đặt,
-- gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán.
SELECT r.room_id,r.room_type,r.room_price,sum(p.payment_amount) as total_amount
FROM Room r join Booking b on r.room_id = b.room_id
            join Payment p on b.booking_id = p.booking_id
GROUP BY r.room_id, r.room_type, r.room_price
HAVING count(b.customer_id) > 3 AND sum(p.payment_amount) > 1000;

--12 Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000,
-- gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền thanh toán.
SELECT c.customer_id,c.customer_full_name,r.room_id,sum(p.payment_amount) total_amount
FROM Customer c join Booking b on b.customer_id = c.customer_id
                join Room    r on b.room_id = r.room_id
                join Payment p on b.booking_id = p.booking_id
GROUP BY c.customer_id, c.customer_full_name, r.room_id
HAVING sum(p.payment_amount) > 1000;

--13 Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" hoặc địa chỉ (address) ở "Hanoi".
-- Sắp xếp kết quả theo họ tên tăng dần.
SELECT c.customer_id, c.customer_full_name, c.customer_email, c.customer_phone
FROM Customer c
WHERE c.customer_full_name ILIKE '%Minh%' OR c.customer_address ILIKE '%Hanoi%'
ORDER BY c.customer_full_name;

--14 Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giá phòng giảm dần.
-- Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).
SELECT r.room_id,r.room_type,r.room_price
FROM Room r
ORDER BY r.room_price DESC
LIMIT 5 OFFSET 5;

--15 Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-10.
-- Cần hiển thị các thông tin sau: Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng
CREATE VIEW customer_room as
SELECT r.room_id,r.room_type,c.customer_id,c.customer_full_name
FROM Customer c join Booking b on b.customer_id = c.customer_id
                join Room    r on b.room_id = r.room_id
WHERE b.check_in_date < '2025-03-10';

--16 Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với điều kiện diện tích phòng lớn hơn 30 m².
-- Cần hiển thị các thông tin sau: Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng
CREATE VIEW customer_room_area as
SELECT c.customer_id,c.customer_full_name,r.room_id,r.room_area
FROM Customer c join Booking b on b.customer_id = c.customer_id
                join Room    r on b.room_id = r.room_id
WHERE r.room_area > 30;


--17 Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking.
-- Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với nội dung “Ngày đặt phòng không thể sau ngày trả phòng được !” và hủy thao tác chèn dữ liệu vào bảng.
CREATE OR REPLACE FUNCTION check_insert_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
    begin
       if new.check_out_date > new.check_in_date
           then raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được !';
       end if;
       return new;
    end;
    $$;
CREATE TRIGGER trg_check_insert_booking BEFORE INSERT ON Booking
    FOR EACH ROW
    EXECUTE FUNCTION check_insert_booking();


--18 Hãy tạo một trigger có tên là update_room_status_on_booking để tự động cập nhật trạng thái phòng thành "Booked"
-- khi một phòng được đặt (khi có bản ghi được INSERT vào bảng Booking).
CREATE OR REPLACE FUNCTION update_room_status_on_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
    begin
        UPDATE Room
        SET room_status = 'Booked'
        WHERE room_id = new.room_id;
        RETURN new;
    end;
    $$;
CREATE TRIGGER trg_update_room_status_on_booking after insert on Booking
    FOR EACH ROW
    EXECUTE FUNCTION update_room_status_on_booking();


--19 Viết store procedure có tên add_customer để thêm mới một khách hàng với đầy đủ các thông tin cần thiết.
CREATE OR REPLACE PROCEDURE add_customer(
    v_customer_id VARCHAR(5),
    v_customer_full_name VARCHAR(100),
    v_customer_email VARCHAR(100),
    v_customer_phone VARCHAR(15),
    v_customer_address VARCHAR(255)
)
LANGUAGE plpgsql
AS $$
    begin
        INSERT INTO Customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address) VALUES
        (v_customer_id,v_customer_full_name,v_customer_email,v_customer_phone,v_customer_address);
    end;
    $$;
CALL add_customer('C006','Nguyen Thanh Nam','namnt@gamil.com','0123456789','Hanoi,Vietnam');


--20 Hãy tạo một Stored Procedure có tên là add_payment để thực hiện việc thêm một thanh toán mới cho một lần đặt phòng.
CREATE OR REPLACE PROCEDURE add_payment(
    v_booking_id INT,
    v_payment_method VARCHAR(50),
    v_payment_date   DATE,
    v_payment_amount DECIMAL(10, 2)
)
LANGUAGE plpgsql
AS $$
    begin
      INSERT INTO Payment(booking_id, payment_method, payment_date, payment_amount) VALUES
     (v_booking_id,v_payment_method,v_payment_date, v_payment_amount);
    end;
    $$;
CALL add_payment(5,'Cash',current_date,123);
