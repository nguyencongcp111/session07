CREATE TABLE patients (
patient_id SERIAL PRIMARY KEY,
full_name VARCHAR(100),
phone VARCHAR(20),
city VARCHAR(50),
symptoms TEXT[]
);
CREATE TABLE doctors (
doctor_id SERIAL PRIMARY KEY,
full_name VARCHAR(100),
department VARCHAR(50)
);
CREATE TABLE appointments (
appointment_id SERIAL PRIMARY KEY,
patient_id INT REFERENCES patients (patient_id),
doctor_id INT REFERENCES doctors (doctor_id),
appointment_date DATE,
diagnosis VARCHAR(200),
fee NUMERIC (10,2)
);

INSERT INTO doctors (full_name, department) VALUES
('Nguyễn Văn An', 'Nội tổng quát'),
('Lê Thị Bình', 'Nhi khoa'),
('Trần Hoàng Gia', 'Tim mạch'),
('Phạm Minh Đức', 'Da liễu'),
('Đặng Thu Thảo', 'Sản phụ khoa');

INSERT INTO patients (full_name, phone, city, symptoms) VALUES
('Nguyễn Hải Đăng', '0901234567', 'Hà Nội', ARRAY['Sốt', 'Ho', 'Đau họng']),
('Trần Thị Mai', '0912345678', 'Đà Nẵng', ARRAY['Đau ngực', 'Khó thở']),
('Lê Văn Cường', '0923456789', 'TP.HCM', ARRAY['Phát ban', 'Ngứa']),
('Phạm Thanh Trúc', '0934567890', 'Cần Thơ', ARRAY['Đau bụng', 'Buồn nôn']),
('Hoàng Minh Khôi', '0945678901', 'Hải Phòng', ARRAY['Đau đầu', 'Chóng mặt']);

INSERT INTO appointments (patient_id, doctor_id, appointment_date, diagnosis, fee) VALUES
(1, 1, '2026-01-10', 'Viêm họng cấp', 200000),
(2, 3, '2026-01-11', 'Rối loạn nhịp tim nhẹ', 500000),
(3, 4, '2026-01-12', 'Viêm da tiếp xúc', 300000),
(4, 5, '2026-01-13', 'Rối loạn tiêu hóa', 250000),
(5, 1, '2026-01-14', 'Suy nhược cơ thể', 200000),
(1, 2, '2026-01-15', 'Kiểm tra sức khỏe định kỳ', 150000),
(2, 3, '2026-01-16', 'Theo dõi huyết áp', 450000),
(3, 4, '2026-01-17', 'Dị ứng thời tiết', 300000),
(4, 2, '2026-01-18', 'Viêm phế quản nhẹ', 250000),
(5, 3, '2026-01-19', 'Thiếu máu nhẹ', 400000);

-- Tạo Index để tăng tốc truy vấn:
-- B-tree: tìm bệnh nhân theo số điện thoại (phone)
create index phone_idx on patients (phone);
select full_name from patients where phone ='0901234567';

-- Hash: tìm bệnh nhân theo city
create index city_idx on patients using hash (city);
select full_name from patients where city = 'Hà Nội';

-- GIN: tìm bệnh nhân theo từ khóa trong mảng symptoms
create index symptoms_idx on patients using gin (symptoms);
select full_name from patients where symptoms = '{"Sốt"}';

-- GiST: tìm cuộc hẹn theo khoảng phí (fee)
create index fee_idx on appointments using gist (fee);
select * from appointments where fee between 200000 and 400000;

-- Tạo Clustered Index trên bảng appointments theo ngày khám
create index ap_date_idx on appointments (appointment_date);
cluster appointments using ap_date_idx;

-- Thực hiện các truy vấn trên View:
-- Tìm top 3 bệnh nhân có tổng phí khám cao nhất

create view v_total_fee as (
select p.full_name, sum(a.fee) as total_fee
from appointments a
join patients p on a.patient_id = p.patient_id
group by p.full_name
);

select * from v_total_fee
order by total_fee desc limit 3;

-- Tính tổng số lượt khám theo bác sĩ
create view v_total_appointments as (select d.full_name, count(appointment_id) as total_appointments from appointments a
join doctors d on a.doctor_id = d.doctor_id
group by d.full_name);

select * from v_total_appointments order by total_appointments desc;

-- Tạo View có thể cập nhật để thay đổi city của bệnh nhân:
CREATE VIEW v_patient_city AS
SELECT patient_id, full_name, city FROM patients WITH CHECK OPTION;

select * from v_patient_city

-- Thử cập nhật thành phố của 1 bệnh nhân qua View và kiểm tra lại bảng patients
update v_patient_city set city = 'TP. Hồ Chí Minh' where city = 'TP.HCM';