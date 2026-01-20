CREATE TABLE customers (
customer_id SERIAL PRIMARY KEY,
full_name VARCHAR(100),
email VARCHAR(100) UNIQUE,
city VARCHAR(50)
);
CREATE TABLE products (
product_id SERIAL PRIMARY KEY,
product_name VARCHAR(100),
category TEXT[],
price NUMERIC(10,2)
);
CREATE TABLE orders (
order_id SERIAL PRIMARY KEY,
customer_id INT REFERENCES customers (customer_id),
product_id INT REFERENCES products (product_id),
order_date DATE,
quantity INT
);

INSERT INTO customers (full_name, email, city) VALUES
('Nguyen Van A', 'vana@email.com', 'Hanoi'),
('Tran Thi B', 'thib@email.com', 'Ho Chi Minh'),
('Le Van C', 'vanc@email.com', 'Da Nang'),
('Pham Minh D', 'minhd@email.com', 'Hanoi'),
('Hoang Thi E', 'thie@email.com', 'Can Tho');

INSERT INTO products (product_name, category, price) VALUES
('iPhone 15', '{"Electronics", "Phone"}', 1200.00),
('MacBook Air', '{"Electronics", "Laptop"}', 1500.00),
('Mechanical Keyboard', '{"Accessories", "PC"}', 150.00),
('Dell Monitor', '{"Electronics", "Monitor"}', 300.00),
('Logitech Mouse', '{"Accessories", "PC"}', 50.00);

INSERT INTO orders (customer_id, product_id, order_date, quantity) VALUES
(1, 1, '2024-01-10', 1), -- Nguyen Van A mua iPhone
(1, 3, '2024-01-12', 2), -- Nguyen Van A mua 2 bàn phím
(2, 2, '2024-01-15', 1), -- Tran Thi B mua MacBook
(2, 5, '2024-01-15', 1), -- Tran Thi B mua chuột
(3, 4, '2024-01-20', 1), -- Le Van C mua màn hình
(4, 1, '2024-02-01', 1), -- Pham Minh D mua iPhone
(4, 2, '2024-02-05', 1), -- Pham Minh D mua MacBook
(5, 3, '2024-02-10', 1), -- Hoang Thi E mua bàn phím
(5, 5, '2024-02-12', 3), -- Hoang Thi E mua 3 chuột
(1, 4, '2024-02-15', 1); -- Nguyen Van A mua thêm màn hình

-- Tối ưu truy vấn tìm kiếm khách hàng và sản phẩm:
-- Tạo chỉ mục B-tree trên cột email để tối ưu tìm khách hàng theo email
create index email_idx on customers(email);
select email from customers;

-- Tạo chỉ mục Hash trên cột city để lọc theo thành phố
create index city_hash_idx on customers using hash (city);
select full_name from customers where city = 'Hanoi';

-- Tạo chỉ mục GIN trên cột category của products để hỗ trợ tìm theo danh mục (mảng)
create index category_gin_idx on products using gin (category);
select product_name from products where category = '{"Electronics", "Phone"}';

-- Tạo chỉ mục GiST trên cột price để hỗ trợ tìm sản phẩm trong khoảng giá
CREATE EXTENSION btree_gist;

create index price_gist_idx on products using gist (price);

select product_name from products where price between 100 and 1000;


-- Thực hiện Clustered Index trên bảng orders theo cột order_date
create index date_idx on orders (order_date);
cluster orders using date_idx;

-- Sử dụng View để:
-- Xem top 3 khách hàng mua nhiều nhất
create view top3_view as (
select c.full_name, sum(o.quantity) as total_quantity from orders o
join customers c on o.customer_id = c.customer_id
group by c.full_name
);

select * from top3_view
order by total_quantity desc
limit 3;

-- Xem tổng doanh thu theo từng sản phẩm

create view v_products_revenue as
(select p.product_name, sum(o.quantity) as total_quantity, sum(p.price) as total_revenue 
from orders o
join products p on o.product_id = p.product_id
group by p.product_name);

select * from v_products_revenue;

-- Thực hành cập nhật dữ liệu qua View có thể ghi:
-- Tạo View cho phép chỉnh sửa city của khách hàng:

CREATE VIEW v_customer_city AS
SELECT customer_id, full_name, city FROM customers WITH CHECK OPTION;

-- Thử cập nhật thành phố của 1 khách hàng qua View và kiểm tra lại bảng gốc


update v_customer_city set city = 'Hai Phong' where customer_id = 4;