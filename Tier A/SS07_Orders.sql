CREATE TABLE customer (
customer_id SERIAL PRIMARY KEY,
full_name VARCHAR(100),
region VARCHAR(50)
);
CREATE TABLE orders (
order_id SERIAL PRIMARY KEY,
customer_id INT REFERENCES customer(customer_id),
total_amount DECIMAL (18,2),
order_date DATE,
status VARCHAR(20)
);
CREATE TABLE product (
product_id SERIAL PRIMARY KEY,
name VARCHAR(100),
price DECIMAL(10,2),
category VARCHAR(50)
);
CREATE TABLE order_detail (
order_id INT REFERENCES orders (order_id),
product_id INT REFERENCES product (product_id), quantity INT
);

INSERT INTO customer (full_name, region) VALUES
('Nguyễn Văn An', 'Miền Bắc'),
('Trần Thị Bình', 'Miền Trung'),
('Lê Hoàng Cường', 'Miền Nam'),
('Phạm Minh Đức', 'Tây Nguyên'),
('Võ Thị Én', 'Miền Tây');

INSERT INTO product (name, price, category) VALUES
('Laptop Dell XPS', 25000000.00, 'Điện tử'),
('iPhone 15 Pro', 28000000.00, 'Điện tử'),
('Chuột Logitech G502', 1200000.00, 'Phụ kiện'),
('Bàn phím cơ Akko', 1500000.00, 'Phụ kiện'),
('Màn hình LG 27 inch', 5500000.00, 'Điện tử'),
('Tai nghe Sony WH', 4000000.00, 'Âm thanh'),
('Loa Bluetooth JBL', 2500000.00, 'Âm thanh'),
('Sạc dự phòng Anker', 800000.00, 'Phụ kiện'),
('Bàn làm việc gỗ', 3200000.00, 'Nội thất'),
('Ghế công thái học', 4500000.00, 'Nội thất');

INSERT INTO orders (customer_id, total_amount, order_date, status) VALUES
(1, 26200000, '2024-01-01', 'Hoàn thành'), (2, 28000000, '2024-01-02', 'Đang giao'),
(3, 1500000, '2024-01-03', 'Hoàn thành'), (4, 5500000, '2024-01-04', 'Đã hủy'),
(5, 4000000, '2024-01-05', 'Hoàn thành'), (1, 1200000, '2024-01-06', 'Hoàn thành'),
(2, 3200000, '2024-01-07', 'Chờ xử lý'), (3, 4500000, '2024-01-08', 'Hoàn thành'),
(4, 2500000, '2024-01-09', 'Hoàn thành'), (5, 800000, '2024-01-10', 'Đang giao'),
(1, 25000000, '2024-01-11', 'Hoàn thành'), (2, 1500000, '2024-01-12', 'Hoàn thành'),
(3, 5500000, '2024-01-13', 'Đã hủy'), (4, 4000000, '2024-01-14', 'Hoàn thành'),
(5, 1200000, '2024-01-15', 'Hoàn thành'), (1, 3200000, '2024-01-16', 'Chờ xử lý'),
(2, 4500000, '2024-01-17', 'Hoàn thành'), (3, 2500000, '2024-01-18', 'Hoàn thành'),
(4, 800000, '2024-01-19', 'Hoàn thành'), (5, 28000000, '2024-01-20', 'Đang giao'),
(1, 1500000, '2024-01-21', 'Hoàn thành'), (2, 5500000, '2024-01-22', 'Hoàn thành'),
(3, 4000000, '2024-01-23', 'Hoàn thành'), (4, 1200000, '2024-01-24', 'Đã hủy'),
(5, 3200000, '2024-01-25', 'Hoàn thành'), (1, 4500000, '2024-01-26', 'Hoàn thành'),
(2, 2500000, '2024-01-27', 'Hoàn thành'), (3, 800000, '2024-01-28', 'Chờ xử lý'),
(4, 25000000, '2024-01-29', 'Hoàn thành'), (5, 1500000, '2024-01-30', 'Hoàn thành');

INSERT INTO order_detail (order_id, product_id, quantity) VALUES
(1, 1, 1), (1, 3, 1), (2, 2, 1), (3, 4, 1), (4, 5, 1),
(5, 6, 1), (6, 3, 1), (7, 9, 1), (8, 10, 1), (9, 7, 1),
(10, 8, 1), (11, 1, 1), (12, 4, 1), (13, 5, 1), (14, 6, 1),
(15, 3, 1), (16, 9, 1), (17, 10, 1), (18, 7, 1), (19, 8, 1),
(20, 2, 1), (21, 4, 1), (22, 5, 1), (23, 6, 1), (24, 3, 1),
(25, 9, 1), (26, 10, 1), (27, 7, 1), (28, 8, 1), (29, 1, 1);

-- Tạo View tổng hợp doanh thu theo khu vực:

CREATE VIEW v_revenue_by_region AS
SELECT c.region, SUM(o.total_amount) AS total_revenue
FROM customer c
JOIN orders o ON c.customer_id=o.customer_id
GROUP BY c.region;

-- Viết truy vấn xem top 3 khu vực có doanh thu cao nhất

select * from v_revenue_by_region order by total_revenue desc limit 3;

-- Tạo View chi tiết đơn hàng có thể cập nhật được:
-- Cập nhật status của đơn hàng thông qua View này
-- Kiểm tra hành vi khi vi phạm điều kiện WITH CHECK OPTION

create view simple_view as
select * from orders
where status = 'Đang giao' or status = 'Đã huỷ' or status = 'Hoàn thành'
with check option;


select * from simple_view order by order_id asc;

update simple_view set status = 'Hoàn thành' where order_id = 2;

-- vi phạm điều kiện
update simple_view set status = 'hoàn thành' where order_id = 10;

CREATE MATERIALIZED VIEW mv_monthly_sales AS
SELECT DATE_TRUNC('month', order_date) AS month, SUM(total_amount) AS monthly_revenue FROM orders
GROUP BY DATE_TRUNC('month', order_date);

select * from mv_monthly_sales

-- Tạo View phức hợp (Nested View):
-- Từ v_revenue_by_region, tạo View mới v_revenue_above_avg chỉ hiển thị khu vực có doanh thu > trung bình toàn quốc

create view v_revenue_above_avg as
select region from v_revenue_by_region
where total_revenue > (select avg(total_revenue) from v_revenue_by_region);

select * from v_revenue_above_avg;