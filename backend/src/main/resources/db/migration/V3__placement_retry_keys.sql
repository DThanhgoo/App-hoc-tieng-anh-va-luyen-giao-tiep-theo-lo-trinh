ALTER TABLE quiz_attempts
    ADD COLUMN placement_retry_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin,
    ADD COLUMN placement_answers VARCHAR(900) CHARACTER SET ascii COLLATE ascii_bin,
    ADD CONSTRAINT uq_placement_retry UNIQUE (user_id, placement_retry_key);
