-- LEVELS
INSERT INTO levels (id, code, title, order_index) VALUES
(1, 'A1', 'Cơ bản', 1),
(2, 'A2', 'Sơ trung cấp', 2),
(3, 'B1', 'Trung cấp', 3);

-- UNITS
INSERT INTO units (id, level_id, title, order_index) VALUES
(1, 1, 'Greetings and Introductions', 1),
(2, 2, 'Daily Life', 1),
(3, 3, 'Travel and Experiences', 1);

-- LESSONS
INSERT INTO lessons (id, unit_id, title, order_index) VALUES
(1, 1, 'Hello and Greetings', 1),
(2, 1, 'Introducing Yourself', 2),
(3, 2, 'Ordering Coffee and Pastries', 1),
(4, 2, 'Asking for Directions', 2),
(5, 3, 'Making Travel Plans', 1),
(6, 3, 'Expressing Opinions', 2);

-- VOCABULARIES
INSERT INTO vocabularies
(lesson_id, word, meaning_vi, example) VALUES
(1, 'hello', 'xin chào', 'Hello, how are you?'),
(1, 'goodbye', 'tạm biệt', 'Goodbye, see you tomorrow.'),
(1, 'morning', 'buổi sáng', 'Good morning, Anna.'),
(1, 'welcome', 'chào mừng', 'Welcome to our class.'),
(1, 'friend', 'bạn bè', 'You are my friend.'),

(2, 'student', 'học sinh, sinh viên', 'I am a student.'),
(2, 'teacher', 'giáo viên', 'She is a teacher.'),
(2, 'country', 'đất nước', 'Vietnam is my country.'),
(2, 'hobby', 'sở thích', 'Reading is my hobby.'),
(2, 'university', 'trường đại học', 'I study at a university.'),

(3, 'beverage', 'đồ uống', 'Would you like a beverage?'),
(3, 'pastry', 'bánh ngọt', 'I would like a pastry.'),
(3, 'menu', 'thực đơn', 'Could I see the menu?'),
(3, 'takeaway', 'mang đi', 'Is this for takeaway?'),
(3, 'receipt', 'biên lai', 'May I have the receipt?'),

(4, 'intersection', 'ngã tư', 'Turn left at the intersection.'),
(4, 'straight', 'thẳng', 'Go straight ahead.'),
(4, 'opposite', 'đối diện', 'The bank is opposite the school.'),
(4, 'nearby', 'gần đây', 'Is there a pharmacy nearby?'),
(4, 'corner', 'góc đường', 'The shop is on the corner.'),

(5, 'destination', 'điểm đến', 'Da Nang is our destination.'),
(5, 'reservation', 'việc đặt chỗ', 'I have a hotel reservation.'),
(5, 'departure', 'sự khởi hành', 'The departure is at eight.'),
(5, 'accommodation', 'chỗ ở', 'We need accommodation.'),
(5, 'itinerary', 'lịch trình', 'Here is our travel itinerary.'),

(6, 'opinion', 'quan điểm', 'In my opinion, it is useful.'),
(6, 'agree', 'đồng ý', 'I agree with your idea.'),
(6, 'disagree', 'không đồng ý', 'I disagree with that statement.'),
(6, 'advantage', 'ưu điểm', 'This method has an advantage.'),
(6, 'recommend', 'đề xuất', 'I recommend studying every day.');

-- GRAMMAR
INSERT INTO grammar_points
(lesson_id, title, explanation_vi, example) VALUES
(1, 'Verb to be', 'Dùng am, is, are với chủ ngữ phù hợp.', 'I am happy.'),
(1, 'Greetings', 'Sử dụng lời chào phù hợp với thời điểm.', 'Good evening!'),

(2, 'Subject pronouns', 'Đại từ chủ ngữ: I, you, he, she, it, we, they.', 'She is a student.'),
(2, 'Present simple', 'Dùng thì hiện tại đơn để nói về thói quen.', 'I study English every day.'),

(3, 'Would like', 'Dùng would like để diễn đạt mong muốn lịch sự.', 'I would like a coffee.'),
(3, 'Could I have', 'Mẫu câu yêu cầu lịch sự khi gọi món.', 'Could I have a sandwich?'),

(4, 'Imperatives', 'Dùng động từ nguyên mẫu để đưa ra chỉ dẫn.', 'Turn right at the corner.'),
(4, 'Prepositions of place', 'Dùng giới từ để mô tả vị trí.', 'The hotel is next to the bank.'),

(5, 'Be going to', 'Diễn đạt kế hoạch hoặc dự định tương lai.', 'We are going to visit Da Nang.'),
(5, 'Present perfect', 'Diễn đạt trải nghiệm hoặc hành động liên quan hiện tại.', 'I have visited Hue twice.'),

(6, 'Expressing opinions', 'Dùng I think hoặc In my opinion để nêu ý kiến.', 'I think learning English is important.'),
(6, 'Although', 'Dùng although để nối hai ý tương phản.', 'Although it is difficult, I enjoy it.');

-- TEMPORARY SEED SOURCE FOR QUESTIONS AND OPTIONS
CREATE TEMPORARY TABLE seed_questions (
    id BIGINT PRIMARY KEY,
    lesson_id BIGINT NULL,
    scope VARCHAR(20) NOT NULL,
    prompt TEXT NOT NULL,
    spoken_text TEXT NULL,
    order_index INT NOT NULL,
    correct_text TEXT NOT NULL,
    wrong1 TEXT NOT NULL,
    wrong2 TEXT NOT NULL,
    wrong3 TEXT NOT NULL
) DEFAULT CHARSET=utf8mb4;

-- 20 PLACEMENT QUESTIONS
INSERT INTO seed_questions VALUES
(1,NULL,'PLACEMENT','I ___ a student.',NULL,1,'am','is','are','be'),
(2,NULL,'PLACEMENT','She ___ my sister.',NULL,2,'is','am','are','be'),
(3,NULL,'PLACEMENT','They ___ happy.',NULL,3,'are','am','is','be'),
(4,NULL,'PLACEMENT','Choose the plural of book.',NULL,4,'books','bookes','bookies','book'),
(5,NULL,'PLACEMENT','He ___ English every day.',NULL,5,'studies','study','studying','studied'),
(6,NULL,'PLACEMENT','What is the opposite of big?',NULL,6,'small','tall','long','fast'),
(7,NULL,'PLACEMENT','I have ___ apple.',NULL,7,'an','a','the two','many'),
(8,NULL,'PLACEMENT','Yesterday, I ___ to school.',NULL,8,'went','go','goes','going'),
(9,NULL,'PLACEMENT','She is ___ than her brother.',NULL,9,'taller','tallest','tall','more tall'),
(10,NULL,'PLACEMENT','Could I ___ a coffee?',NULL,10,'have','had','having','has'),
(11,NULL,'PLACEMENT','There ___ two chairs.',NULL,11,'are','is','am','be'),
(12,NULL,'PLACEMENT','We are going ___ visit Hue.',NULL,12,'to','at','in','on'),
(13,NULL,'PLACEMENT','I ___ never visited Japan.',NULL,13,'have','has','am','was'),
(14,NULL,'PLACEMENT','If it rains, we ___ stay home.',NULL,14,'will','would have','had','were'),
(15,NULL,'PLACEMENT','This book was ___ by a famous writer.',NULL,15,'written','wrote','write','writing'),
(16,NULL,'PLACEMENT','She has lived here ___ 2020.',NULL,16,'since','for','during','until'),
(17,NULL,'PLACEMENT','I enjoy ___ English.',NULL,17,'learning','learn','learned','to learned'),
(18,NULL,'PLACEMENT','Although he was tired, he ___.',NULL,18,'continued working','continue work','continuing','to continue'),
(19,NULL,'PLACEMENT','He asked me where I ___.',NULL,19,'lived','live yesterday','living','am live'),
(20,NULL,'PLACEMENT','If I had more time, I ___ travel more.',NULL,20,'would','will','am','have');

-- QUIZ: LESSON 1
INSERT INTO seed_questions VALUES
(101,1,'QUIZ','What does hello mean?',NULL,1,'Xin chào','Tạm biệt','Cảm ơn','Xin lỗi'),
(102,1,'QUIZ','I ___ happy.',NULL,2,'am','is','are','be'),
(103,1,'QUIZ','What do you say in the morning?',NULL,3,'Good morning','Good night','Goodbye','Thank you'),
(104,1,'QUIZ','You ___ my friend.',NULL,4,'are','am','is','be');

-- QUIZ: LESSON 2
INSERT INTO seed_questions VALUES
(201,2,'QUIZ','She ___ a teacher.',NULL,1,'is','am','are','be'),
(202,2,'QUIZ','What does hobby mean?',NULL,2,'Sở thích','Quốc gia','Giáo viên','Trường học'),
(203,2,'QUIZ','He ___ at a university.',NULL,3,'studies','study','studying','studys'),
(204,2,'QUIZ','Choose the correct introduction.',NULL,4,'My name is Mai.','My name are Mai.','I name Mai.','Me name is Mai.');

-- QUIZ: LESSON 3
INSERT INTO seed_questions VALUES
(301,3,'QUIZ','Could I ___ a coffee?',NULL,1,'have','had','having','has'),
(302,3,'QUIZ','What does receipt mean?',NULL,2,'Biên lai','Thực đơn','Đồ uống','Bánh ngọt'),
(303,3,'QUIZ','Choose the polite request.',NULL,3,'I would like a tea.','Give me tea now.','Tea me.','I am tea.'),
(304,3,'QUIZ','Takeaway means ___.',NULL,4,'Mang đi','Ăn tại chỗ','Miễn phí','Thanh toán');

-- QUIZ: LESSON 4
INSERT INTO seed_questions VALUES
(401,4,'QUIZ','Go ___ ahead.',NULL,1,'straight','opposite','corner','nearby'),
(402,4,'QUIZ','The bank is ___ the school.',NULL,2,'opposite','straight','turn','go'),
(403,4,'QUIZ','Choose the correct instruction.',NULL,3,'Turn left.','Turning left yesterday.','Turns left you.','Left turning is.'),
(404,4,'QUIZ','What does intersection mean?',NULL,4,'Ngã tư','Nhà ga','Khách sạn','Sân bay');

-- QUIZ: LESSON 5
INSERT INTO seed_questions VALUES
(501,5,'QUIZ','We are going ___ visit Da Nang.',NULL,1,'to','at','in','on'),
(502,5,'QUIZ','What does itinerary mean?',NULL,2,'Lịch trình','Biên lai','Hành lý','Đồ uống'),
(503,5,'QUIZ','I have ___ Hue twice.',NULL,3,'visited','visit','visiting','visits'),
(504,5,'QUIZ','A hotel reservation is ___.',NULL,4,'A room booking','A bus ticket','A souvenir','A meal');

-- QUIZ: LESSON 6
INSERT INTO seed_questions VALUES
(601,6,'QUIZ','In my ___, it is useful.',NULL,1,'opinion','agree','recommend','advantage'),
(602,6,'QUIZ','I agree ___ you.',NULL,2,'with','at','on','to'),
(603,6,'QUIZ','___ it is difficult, I enjoy it.',NULL,3,'Although','Because of','During','Until'),
(604,6,'QUIZ','What does recommend mean?',NULL,4,'Đề xuất','Phản đối','Quên','Từ chối');

-- LISTENING: TWO QUESTIONS PER LESSON
INSERT INTO seed_questions VALUES
(111,1,'LISTENING','What greeting did you hear?',
 'Good morning, Anna.',1,'Good morning','Good night','Good afternoon','Goodbye'),
(112,1,'LISTENING','When will they meet again?',
 'Goodbye, see you tomorrow.',2,'Tomorrow','Today','Next year','Last week'),

(211,2,'LISTENING','What is her occupation?',
 'I am a student at a university.',1,'Student','Doctor','Chef','Driver'),
(212,2,'LISTENING','What is her hobby?',
 'My favorite hobby is reading.',2,'Reading','Swimming','Cooking','Dancing'),

(311,3,'LISTENING','What does the customer order?',
 'I would like an iced coffee and a pastry.',1,'Coffee and a pastry','Tea and a cake','Juice and a sandwich','Water and a salad'),
(312,3,'LISTENING','Does the customer want takeaway?',
 'Could I have this coffee to take away?',2,'Yes','No','Not sure','No coffee'),

(411,4,'LISTENING','Which direction should you turn?',
 'Turn left at the intersection.',1,'Left','Right','Back','Straight'),
(412,4,'LISTENING','Where is the bank?',
 'The bank is opposite the school.',2,'Opposite the school','Inside the school','Behind the hotel','Next to the airport'),

(511,5,'LISTENING','Where are they going?',
 'We are going to visit Da Nang next weekend.',1,'Da Nang','Hue','Hanoi','Can Tho'),
(512,5,'LISTENING','What time is the departure?',
 'Our train departure is at eight in the morning.',2,'8 AM','8 PM','9 AM','10 AM'),

(611,6,'LISTENING','What does the speaker think?',
 'In my opinion, learning English every day is useful.',1,'Learning English is useful','English is unnecessary','English is too easy','Studying is impossible'),
(612,6,'LISTENING','Does the speaker agree?',
 'I agree with your idea about studying together.',2,'Yes','No','Not mentioned','Only on weekends');

-- INSERT QUESTIONS
INSERT INTO questions
(id, lesson_id, scope, type, prompt, spoken_text, order_index)
SELECT
    id,
    lesson_id,
    scope,
    'SINGLE_CHOICE',
    prompt,
    spoken_text,
    order_index
FROM seed_questions
ORDER BY id;

-- INSERT FOUR OPTIONS PER QUESTION
-- Rotate correct answers so they are not always option A.
INSERT INTO question_options
(question_id, `text`, is_correct, order_index)
SELECT
    q.id,
    CASE MOD(p.n + q.id, 4)
        WHEN 0 THEN q.correct_text
        WHEN 1 THEN q.wrong1
        WHEN 2 THEN q.wrong2
        WHEN 3 THEN q.wrong3
    END,
    MOD(p.n + q.id, 4) = 0,
    p.n + 1
FROM seed_questions q
CROSS JOIN (
    SELECT 0 AS n
    UNION ALL SELECT 1
    UNION ALL SELECT 2
    UNION ALL SELECT 3
) p
ORDER BY q.id, p.n;

DROP TEMPORARY TABLE seed_questions;

-- CONVERSATION SCENARIOS
INSERT INTO conversation_scenarios
(id, level_id, title, description) VALUES
(1,1,'Meeting a New Friend',
 'Chào hỏi và giới thiệu bản thân với một người bạn mới.'),
(2,2,'At a Coffee Shop',
 'Gọi đồ uống và bánh tại quán cà phê.'),
(3,3,'Hotel Check-in',
 'Giao tiếp khi nhận phòng khách sạn.');

-- SCENARIO STEPS
INSERT INTO scenario_steps
(scenario_id, order_index, partner_text,
 hints_json, expected_responses_json) VALUES

(1,1,'Hello! What is your name?',
 JSON_ARRAY('My name is...', 'I am...'),
 JSON_ARRAY('My name is Mai.', 'I am Mai.')),

(1,2,'Nice to meet you! Where are you from?',
 JSON_ARRAY('I am from...', 'Vietnam'),
 JSON_ARRAY('I am from Vietnam.')),

(1,3,'What is your favorite hobby?',
 JSON_ARRAY('My hobby is...', 'I like...'),
 JSON_ARRAY('My hobby is reading.', 'I like reading.')),

(2,1,'Good morning! What can I get for you?',
 JSON_ARRAY('I would like...', 'Could I have...'),
 JSON_ARRAY('I would like a coffee.', 'Could I have an iced coffee?')),

(2,2,'Would you like anything to eat?',
 JSON_ARRAY('Yes, please.', 'A pastry'),
 JSON_ARRAY('Yes, I would like a pastry.', 'No, thank you.')),

(2,3,'Is that for here or takeaway?',
 JSON_ARRAY('For here, please.', 'Takeaway, please.'),
 JSON_ARRAY('For here, please.', 'Takeaway, please.')),

(3,1,'Welcome to our hotel. Do you have a reservation?',
 JSON_ARRAY('I have a reservation.', 'Under the name...'),
 JSON_ARRAY('Yes, I have a reservation under the name Nguyen.')),

(3,2,'Could you show me your identification, please?',
 JSON_ARRAY('Certainly.', 'Here is my...'),
 JSON_ARRAY('Certainly. Here is my passport.')),

(3,3,'Your room is ready. Do you have any questions?',
 JSON_ARRAY('What time...', 'Could you tell me...'),
 JSON_ARRAY('What time is breakfast?', 'Could you tell me the Wi-Fi password?'));