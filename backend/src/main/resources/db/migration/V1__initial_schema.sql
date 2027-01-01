CREATE TABLE levels (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(2) NOT NULL UNIQUE,
    title VARCHAR(100) NOT NULL,
    order_index INT NOT NULL UNIQUE,
    CHECK (code IN ('A1', 'A2', 'B1'))
);

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    firebase_uid VARCHAR(128) COLLATE utf8mb4_bin NOT NULL UNIQUE,
    display_name VARCHAR(120) NOT NULL,
    email VARCHAR(255),
    current_level_id BIGINT,
    daily_goal_minutes INT NOT NULL DEFAULT 15,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (current_level_id) REFERENCES levels(id),
    CHECK (daily_goal_minutes > 0)
);

CREATE TABLE units (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    level_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    order_index INT NOT NULL,
    FOREIGN KEY (level_id) REFERENCES levels(id),
    UNIQUE (level_id, order_index)
);

CREATE TABLE lessons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    unit_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    order_index INT NOT NULL,
    FOREIGN KEY (unit_id) REFERENCES units(id),
    UNIQUE (unit_id, order_index)
);

CREATE TABLE vocabularies (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lesson_id BIGINT NOT NULL,
    word VARCHAR(255) NOT NULL,
    meaning_vi VARCHAR(500) NOT NULL,
    example TEXT,
    FOREIGN KEY (lesson_id) REFERENCES lessons(id)
);

CREATE TABLE grammar_points (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lesson_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    explanation_vi TEXT NOT NULL,
    example TEXT,
    FOREIGN KEY (lesson_id) REFERENCES lessons(id)
);

CREATE TABLE questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    lesson_id BIGINT,
    scope VARCHAR(20) NOT NULL,
    type VARCHAR(30) NOT NULL DEFAULT 'SINGLE_CHOICE',
    prompt TEXT NOT NULL,
    spoken_text TEXT,
    order_index INT NOT NULL,
    FOREIGN KEY (lesson_id) REFERENCES lessons(id),
    CHECK (scope IN ('PLACEMENT', 'QUIZ', 'LISTENING')),
    CHECK (type = 'SINGLE_CHOICE'),
    CHECK (
        (scope = 'PLACEMENT' AND lesson_id IS NULL)
        OR
        (scope IN ('QUIZ', 'LISTENING') AND lesson_id IS NOT NULL)
    )
);

CREATE TABLE question_options (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    question_id BIGINT NOT NULL,
    `text` TEXT NOT NULL,
    is_correct BOOLEAN NOT NULL DEFAULT FALSE,
    order_index INT NOT NULL,
    FOREIGN KEY (question_id) REFERENCES questions(id),
    UNIQUE (question_id, order_index)
);

CREATE TABLE quiz_attempts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    lesson_id BIGINT,
    scope VARCHAR(20) NOT NULL,
    correct_count INT NOT NULL,
    total_questions INT NOT NULL,
    score_percent INT NOT NULL,
    recommended_level BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (lesson_id) REFERENCES lessons(id),
    FOREIGN KEY (recommended_level) REFERENCES levels(id),
    CHECK (scope IN ('PLACEMENT', 'QUIZ', 'LISTENING')),
    CHECK (total_questions > 0),
    CHECK (correct_count BETWEEN 0 AND total_questions),
    CHECK (score_percent BETWEEN 0 AND 100),
    CHECK (
        (scope = 'PLACEMENT' AND lesson_id IS NULL)
        OR
        (scope IN ('QUIZ', 'LISTENING') AND lesson_id IS NOT NULL)
    )
);

CREATE TABLE user_progress (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    lesson_id BIGINT NOT NULL,
    completed_at TIMESTAMP NOT NULL,
    best_score INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (lesson_id) REFERENCES lessons(id),
    UNIQUE (user_id, lesson_id),
    CHECK (best_score BETWEEN 0 AND 100)
);

CREATE TABLE conversation_scenarios (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    level_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    FOREIGN KEY (level_id) REFERENCES levels(id)
);

CREATE TABLE scenario_steps (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    scenario_id BIGINT NOT NULL,
    order_index INT NOT NULL,
    partner_text TEXT NOT NULL,
    hints_json JSON NOT NULL,
    expected_responses_json JSON NOT NULL,
    FOREIGN KEY (scenario_id)
        REFERENCES conversation_scenarios(id),
    UNIQUE (scenario_id, order_index)
);

CREATE TABLE scenario_completions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    scenario_id BIGINT NOT NULL,
    completed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (scenario_id)
        REFERENCES conversation_scenarios(id),
    UNIQUE (user_id, scenario_id)
);

CREATE TABLE conversation_sessions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    level_id BIGINT NOT NULL,
    scenario_id BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (level_id) REFERENCES levels(id),
    FOREIGN KEY (scenario_id)
        REFERENCES conversation_scenarios(id)
);

CREATE TABLE conversation_messages (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    session_id BIGINT NOT NULL,
    `role` VARCHAR(20) NOT NULL,
    `text` TEXT NOT NULL,
    client_message_id VARCHAR(36)
        CHARACTER SET ascii COLLATE ascii_bin,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (session_id)
        REFERENCES conversation_sessions(id),
    UNIQUE (session_id, client_message_id),
    CHECK (`role` IN ('USER', 'ASSISTANT'))
);

CREATE INDEX idx_questions_lookup
    ON questions(lesson_id, scope, order_index);

CREATE INDEX idx_quiz_attempts_user
    ON quiz_attempts(user_id, scope, created_at);

CREATE INDEX idx_conversation_messages_session
    ON conversation_messages(session_id, created_at);
