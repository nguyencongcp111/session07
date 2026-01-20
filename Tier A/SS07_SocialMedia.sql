
CREATE TABLE post (
post_id SERIAL PRIMARY KEY,
user_id INT NOT NULL,
content TEXT,
tags TEXT[],
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
is_public BOOLEAN DEFAULT TRUE
);
CREATE TABLE post_like (
user_id INT NOT NULL,
post_id INT NOT NULL,
liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
PRIMARY KEY (user_id, post_id)
);

INSERT INTO post (user_id, content, tags, is_public) VALUES
(1, 'Chào buổi sáng mọi người!', ARRAY['greeting', 'morning'], true),
(2, 'Hôm nay trời đẹp quá, đi dạo thôi.', ARRAY['weather', 'outdoor'], true),
(3, 'Đang học lập trình SQL cơ bản.', ARRAY['learning', 'sql', 'tech'], true),
(4, 'Review món bún chả cực ngon tại Hà Nội.', ARRAY['food', 'review', 'hanoi'], true),
(5, 'Làm sao để dậy sớm mỗi ngày?', ARRAY['lifestyle', 'health'], true),
(6, 'Vừa hoàn thành dự án đầu tay!', ARRAY['career', 'coding'], true),
(7, 'Phim mới của Marvel đỉnh thực sự.', ARRAY['movie', 'marvel'], true),
(8, 'Chia sẻ bí quyết quản lý thời gian.', ARRAY['productivity', 'tips'], true),
(9, 'Cảnh hoàng hôn chiều nay thật buồn.', ARRAY['nature', 'sunset'], true),
(10, 'Tìm đồng đội học nhóm tiếng Anh.', ARRAY['education', 'english'], true),
(1, 'Sách hay nên đọc trong tháng này.', ARRAY['books', 'reading'], true),
(2, 'Cách làm bánh mì tại nhà đơn giản.', ARRAY['cooking', 'recipe'], true),
(3, 'Tại sao chúng ta nên tập thể dục?', ARRAY['health', 'fitness'], true),
(4, 'Du lịch Sa Pa mùa này có gì đẹp?', ARRAY['travel', 'sapa'], true),
(5, 'Đừng bao giờ bỏ cuộc!', ARRAY['motivation', 'quotes'], true),
(6, 'Cập nhật tin tức công nghệ mới nhất.', ARRAY['tech', 'news'], true),
(7, 'Ảnh chụp từ iPhone 15 Pro.', ARRAY['photography', 'iphone'], true),
(8, 'Podcast giúp bạn thư giãn cuối tuần.', ARRAY['entertainment', 'podcast'], true),
(9, 'Mèo của mình mới được 3 tháng tuổi.', ARRAY['pets', 'cat'], true),
(10, 'Trải nghiệm làm việc từ xa (Remote).', ARRAY['work', 'remote'], true),
(1, 'Học ReactJS bắt đầu từ đâu?', ARRAY['coding', 'reactjs'], true),
(2, 'Lợi ích của việc uống nước lọc.', ARRAY['health', 'water'], true),
(3, 'Top 5 quán cà phê yên tĩnh tại TP.HCM.', ARRAY['coffee', 'saigon'], true),
(4, 'Phối đồ đi chơi tết 2024.', ARRAY['fashion', 'tet'], true),
(5, 'Suy ngẫm về giá trị của hạnh phúc.', ARRAY['philosophy', 'life'], false),
(6, 'Hướng dẫn cài đặt PostgreSQL.', ARRAY['database', 'sql'], true),
(7, 'Những sai lầm khi mới tập Gym.', ARRAY['fitness', 'gym'], true),
(8, 'Album nhạc mới của Sơn Tùng M-TP.', ARRAY['music', 'vpop'], true),
(9, 'Bảo mật thông tin trên mạng xã hội.', ARRAY['security', 'internet'], true),
(10, 'Chúc mọi người ngủ ngon!', ARRAY['night', 'rest'], true);

INSERT INTO post_like (user_id, post_id) VALUES
(1, 2), (1, 5), (1, 10),
(2, 1), (2, 3), (2, 15),
(3, 1), (3, 4), (3, 20),
(4, 2), (4, 7), (4, 25),
(5, 3), (5, 8), (5, 30),
(6, 4), (6, 12), (6, 18),
(7, 5), (7, 11), (7, 22),
(8, 6), (8, 9), (8, 28),
(9, 7), (9, 13), (9, 21),
(10, 8), (10, 14), (10, 26);

--Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
-- So sánh hiệu suất trước và sau khi tạo chỉ mục

select * from post
where is_public = true and content ilike '%Du lịch%'

create index dulich_post_idx on post(lower(content))

-- nhanh hơn so với trước khi tạo chỉ mục.

-- Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags):
-- Tạo GIN Index cho cột tags
-- Phân tích hiệu suất bằng EXPLAIN ANALYZE

create index travel_tag_idx on post using gin(tags);

explain analyze select * from post where tags @> array['travel'];

-- Tối ưu hóa truy vấn tìm bài đăng mới trong 7 ngày gần nhất:
-- Tạo Partial Index cho bài viết công khai gần đây:

CREATE INDEX idx_post_recent_public
ON post(created_at DESC)
WHERE is_public = TRUE;

-- Kiểm tra hiệu suất với truy vấn:
SELECT  * FROM post
WHERE is_public = TRUE AND created_at >= NOW() - INTERVAL '7 days';

-- Phân tích chỉ mục tổng hợp (Composite Index):
-- Tạo chỉ mục (user_id, created_at DESC)
-- Kiểm tra hiệu suất khi người dùng xem “bài đăng gần đây của bạn bè”

create index friends_post_idx on post (user_id, created_at DESC)
where is_public = true;

EXPLAIN SELECT * FROM post
WHERE is_public = TRUE AND created_at >= NOW() - INTERVAL '7 days';