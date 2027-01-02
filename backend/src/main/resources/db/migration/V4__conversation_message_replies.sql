ALTER TABLE conversation_messages
    ADD COLUMN reply_to_message_id BIGINT,
    ADD CONSTRAINT fk_conversation_reply FOREIGN KEY (reply_to_message_id) REFERENCES conversation_messages(id),
    ADD CONSTRAINT uq_conversation_reply UNIQUE (reply_to_message_id);
