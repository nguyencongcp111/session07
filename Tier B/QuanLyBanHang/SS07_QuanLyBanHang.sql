CREATE TABLE customer (
customer_id SERIAL PRIMARY KEY,
full_name VARCHAR(100),
email VARCHAR(100),
phone VARCHAR(15)
);
CREATE TABLE orders (
order_id SERIAL PRIMARY KEY,
customer_id INT REFERENCES customer (customer_id),
total_amount DECIMAL (10,2),
order_date DATE
);

INSERT INTO customer (full_name, email, phone) VALUES
('Nguyen Van A', 'a.nguyen@email.com', '0901234567'),
('Tran Thi B', 'b.tran@email.com', '0912345678'),
('Le Van C', 'c.le@email.com', '0923456789'),
('Pham Minh D', 'd.pham@email.com', '0934567890'),
('Hoang Thi E', 'e.hoang@email.com', '0945678901'),
('Vo Van F', 'f.vo@email.com', '0956789012'),
('Phan Thi G', 'g.phan@email.com', '0967890123'),
('Do Thanh H', 'h.do@email.com', '0978901234'),
('Truong Van I', 'i.truong@email.com', '0989012345'),
('Bui Thi K', 'k.bui@email.com', '0990123456'),
('Dang Van L', 'l.dang@email.com', '0812345678'),
('Ngo Thi M', 'm.ngo@email.com', '0823456789'),
('Duong Van N', 'n.duong@email.com', '0834567890'),
('Ly Thi O', 'o.ly@email.com', '0845678901'),
('Dinh Van P', 'p.dinh@email.com', '0856789012'),
('Lam Thi Q', 'q.lam@email.com', '0867890123'),
('Mai Van R', 'r.mai@email.com', '0878901234'),
('Trinh Thi S', 's.trinh@email.com', '0889012345'),
('Vu Van T', 't.vu@email.com', '0890123456'),
('Quach Thi U', 'u.quach@email.com', '0701234567');

INSERT INTO orders (customer_id, total_amount, order_date) VALUES
(1, 150.50, '2023-10-01'),
(2, 200.00, '2023-10-02'),
(3, 75.25, '2023-10-03'),
(4, 320.00, '2023-10-05'),
(5, 50.00, '2023-10-06'),
(1, 120.75, '2023-10-07'),
(6, 450.00, '2023-10-08'),
(7, 89.99, '2023-10-10'),
(8, 210.30, '2023-10-11'),
(9, 135.00, '2023-10-12'),
(10, 500.00, '2023-10-14'),
(11, 25.50, '2023-10-15'),
(12, 175.40, '2023-10-16'),
(13, 99.00, '2023-10-18'),
(14, 310.20, '2023-10-19'),
(15, 65.00, '2023-10-20'),
(16, 142.80, '2023-10-21'),
(17, 280.00, '2023-10-22'),
(18, 115.60, '2023-10-24'),
(19, 45.00, '2023-10-25');



select c.full_name, o.total_amount, o.order_date from orders o
join customer c on o.customer_id = c.customer_id;

-- Tạo một View tên v_order_summary hiển thị:
-- full_name, total_amount, order_date
-- (ẩn thông tin email và phone)

create view v_order_summary as (
select c.full_name, o.total_amount, o.order_date from orders o
join customer c on o.customer_id = c.customer_id
);

-- Viết truy vấn để xem tất cả dữ liệu từ View

select * from v_order_summary order by order_date asc;

-- Cập nhật tổng tiền đơn hàng thông qua View (gợi ý: dùng WITH CHECK OPTION nếu cần)

update orders set total_amount = 80
where total_amount = 75.25;

-- Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng

insert into orders (customer_id, total_amount, order_date) VALUES
(3, 75.25, '2023-11-03'),
(4, 320.00, '2023-11-05'),
(5, 50.00, '2023-11-06'),
(1, 120.75, '2023-11-07'),
(6, 450.00, '2023-11-08');



create view v_monthly_sales as 
(select extract(month from order_date), sum(total_amount) from orders
group by extract(month from order_date));

select * from v_monthly_sales;

-- Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL

create materialized view v_materialized_monthly_sales as 
(select extract(month from order_date), sum(total_amount) from orders
group by extract(month from order_date));

select * from v_materialized_monthly_sales;

drop view v_monthly_sales;

-- drop view như drop table bình thường

drop materialized view v_materialized_monthly_sales;

-- drop materialized view như xoá các bản ghi có sẵn