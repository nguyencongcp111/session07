CREATE TABLE book (
book_id SERIAL PRIMARY KEY,
title VARCHAR(255),
author VARCHAR(100),
genre VARCHAR(50),
price DECIMAL(10,2),
description TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO book (title, author, genre, price, description) VALUES
('Đắc Nhân Tâm', 'Dale Carnegie', 'Self-help', 120000.00, 'Cuốn sách nổi tiếng về nghệ thuật giao tiếp và thu phục lòng người.'),
('Nhà Giả Kim', 'Paulo Coelho', 'Fiction', 89000.00, 'Hành trình đi tìm kho báu và định mệnh của chàng chăn cừu Santiago.'),
('Clean Code', 'Robert C. Martin', 'Technology', 450000.00, 'Hướng dẫn viết mã nguồn sạch và hiệu quả cho lập trình viên.'),
('Số Đỏ', 'Vũ Trọng Phụng', 'Classic', 75000.00, 'Tác phẩm trào phúng kinh điển của văn học Việt Nam.'),
('Sapiens', 'Yuval Noah Harari', 'History', 210000.00, 'Lược sử về loài người từ thời đồ đá đến hiện đại.'),
('Harry Potter và Hòn Đá Phù Thủy', 'J.K. Rowling', 'Fantasy', 155000.00, 'Cậu bé Harry Potter khám phá ra thế giới phép thuật.'),
('Tắt Đèn', 'Ngô Tất Tố', 'Classic', 55000.00, 'Bức tranh hiện thực về đời sống nông dân Việt Nam thời phong kiến.'),
('Think and Grow Rich', 'Napoleon Hill', 'Finance', 110000.00, 'Các nguyên tắc để đạt được sự giàu có và thành công.'),
('Mắt Biếc', 'Nguyễn Nhật Ánh', 'Romance', 95000.00, 'Câu chuyện tình đơn phương đầy hoài niệm của Ngạn dành cho Hà Lan.'),
('The Pragmatic Programmer', 'Andrew Hunt', 'Technology', 520000.00, 'Những lời khuyên thực tế để trở thành một lập trình viên giỏi.'),
('Tuổi Trẻ Đáng Giá Bao Nhiêu', 'Rosie Nguyễn', 'Self-help', 80000.00, 'Những chia sẻ dành cho giới trẻ về cách sống và học tập.'),
('Hai Số Phận', 'Jeffrey Archer', 'Fiction', 185000.00, 'Cuộc đời đối lập của hai người đàn ông sinh cùng ngày cùng giờ.'),
('Bắt Trẻ Đồng Xanh', 'J.D. Salinger', 'Classic', 92000.00, 'Suy nghĩ và nổi loạn của lứa tuổi thanh thiếu niên.'),
('1984', 'George Orwell', 'Dystopian', 125000.00, 'Một cái nhìn u tối về xã hội bị kiểm soát tuyệt đối.'),
('Lược Sử Thời Gian', 'Stephen Hawking', 'Science', 140000.00, 'Khám phá những bí ẩn của vũ trụ và hố đen.'),
('Tôi Thấy Hoa Vàng Trên Cỏ Xanh', 'Nguyễn Nhật Ánh', 'Children', 98000.00, 'Ký ức tuổi thơ ở một vùng quê nghèo miền Trung.'),
('Atomic Habits', 'James Clear', 'Self-help', 175000.00, 'Cách xây dựng thói quen tốt và loại bỏ thói quen xấu.'),
('The Great Gatsby', 'F. Scott Fitzgerald', 'Classic', 115000.00, 'Sự phù phiếm của giấc mơ Mỹ những năm 1920.'),
('JavaScript: The Good Parts', 'Douglas Crockford', 'Technology', 380000.00, 'Tập trung vào những phần tinh túy nhất của ngôn ngữ JavaScript.'),
('Dế Mèn Phiêu Lưu Ký', 'Tô Hoài', 'Children', 65000.00, 'Cuộc hành trình đầy thú vị của chú Dế Mèn dũng cảm.'),
('Rich Dad Poor Dad', 'Robert Kiyosaki', 'Finance', 135000.00, 'Bài học về quản lý tài chính cá nhân từ hai người cha.'),
('Anna Karenina', 'Leo Tolstoy', 'Classic', 240000.00, 'Bi kịch tình yêu và xã hội Nga thế kỷ 19.'),
('The Hobbit', 'J.R.R. Tolkien', 'Fantasy', 160000.00, 'Cuộc phiêu lưu bất ngờ của Bilbo Baggins.'),
('Kafka bên bờ biển', 'Haruki Murakami', 'Magic Realism', 195000.00, 'Sự đan xen kỳ ảo giữa thế giới thực và những giấc mơ.'),
('Deep Work', 'Cal Newport', 'Self-help', 150000.00, 'Kỹ năng làm việc tập trung trong một thế giới đầy xao nhãng.'),
('The Alchemist', 'Paulo Coelho', 'Fiction', 90000.00, 'Follow your dreams and listen to your heart.'),
('Don Quixote', 'Miguel de Cervantes', 'Classic', 280000.00, 'Cuộc phiêu lưu của hiệp sĩ mộng mơ xứ Mancha.'),
('Introduction to Algorithms', 'Thomas H. Cormen', 'Technology', 950000.00, 'Sách giáo khoa kinh điển về thuật toán.'),
('Chiếc Thuyền Ngoài Xa', 'Nguyễn Minh Châu', 'Literature', 45000.00, 'Những chiêm nghiệm về nghệ thuật và cuộc đời.'),
('Sherlock Holmes', 'Arthur Conan Doyle', 'Mystery', 210000.00, 'Những vụ án ly kỳ của thám tử lừng danh nhất thế giới.');

-- tạo các index cho từng truy vấn, explain analyze --
create index author_idx on book (author);

explain select * from book
where author ilike '%Rowling%';

alter user postgres with superuser;

create index genre_hash_idx on book using hash (genre);

explain analyze select * from book
where genre = 'Fantasy';


create extension pg_trgm;
CREATE EXTENSION btree_gin;


-- thử Btree cho genre, GIN cho title --
create index title_idx on book using gin (title);

explain analyze select * from book
where title ilike '%The Alchemist%'

create index genre_btree_idx on book (genre);
explain analyze select * from book where genre = 'Fantasy';

create index title_idx on book using gin (title);

-- tạo cluster cho genre (nên tạo với btree index) --
cluster book using genre_btree_idx