package com.englishlearning.repository;

import com.englishlearning.dto.ConversationPayloads.Message;
import com.englishlearning.dto.ConversationPayloads.Scenario;
import com.englishlearning.dto.ConversationPayloads.Session;
import com.englishlearning.dto.ConversationPayloads.Step;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Repository;
import tools.jackson.databind.ObjectMapper;

import java.sql.Statement;
import java.sql.Types;
import java.time.Instant;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

@Repository
public class ConversationRepository {
    private static final RowMapper<Scenario> SCENARIO = (row, index) ->
            new Scenario(row.getLong("id"), row.getString("title"), row.getString("code"),
                    row.getString("description"));
    private static final String MESSAGE_COLUMNS = "id, role, text, UNIX_TIMESTAMP(created_at) AS epoch";

    private final JdbcTemplate jdbc;
    private final ObjectMapper json;

    public ConversationRepository(JdbcTemplate jdbc, ObjectMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    public List<Scenario> scenarios(long levelId) {
        return jdbc.query("""
                SELECT s.id, s.title, l.code, s.description
                FROM conversation_scenarios s JOIN levels l ON l.id = s.level_id
                WHERE s.level_id = ? ORDER BY s.id
                """, SCENARIO, levelId);
    }

    public Optional<Scenario> scenario(long id) {
        return jdbc.query("""
                SELECT s.id, s.title, l.code, s.description
                FROM conversation_scenarios s JOIN levels l ON l.id = s.level_id WHERE s.id = ?
                """, SCENARIO, id).stream().findFirst();
    }

    public List<Step> steps(long id) {
        return jdbc.query("""
                SELECT id, order_index, partner_text, hints_json, expected_responses_json
                FROM scenario_steps WHERE scenario_id = ? ORDER BY order_index
                """, (row, index) -> new Step(row.getLong("id"), row.getInt("order_index"),
                row.getString("partner_text"), strings(row.getString("hints_json")),
                strings(row.getString("expected_responses_json"))), id);
    }

    private List<String> strings(String value) {
        return Arrays.asList(json.readValue(value, String[].class));
    }

    public void complete(long userId, long scenarioId) {
        jdbc.update("""
                INSERT INTO scenario_completions (user_id, scenario_id) VALUES (?, ?)
                ON DUPLICATE KEY UPDATE completed_at = completed_at
                """, userId, scenarioId);
    }

    public long createSession(long userId, long levelId, Long scenarioId) {
        var keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO conversation_sessions (user_id, level_id, scenario_id) VALUES (?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, userId);
            statement.setLong(2, levelId);
            statement.setObject(3, scenarioId, Types.BIGINT);
            return statement;
        }, keys);
        return keys.getKey().longValue();
    }

    public Optional<Session> session(long id, long userId) {
        return jdbc.query("""
                SELECT s.id, l.code, s.scenario_id, UNIX_TIMESTAMP(s.created_at) AS epoch
                FROM conversation_sessions s JOIN levels l ON l.id = s.level_id
                WHERE s.id = ? AND s.user_id = ?
                """, (row, index) -> new Session(row.getLong("id"), row.getString("code"),
                row.getObject("scenario_id", Long.class), Instant.ofEpochSecond(row.getLong("epoch"))),
                id, userId).stream().findFirst();
    }

    public boolean lockSession(long id, long userId) {
        return !jdbc.query("SELECT id FROM conversation_sessions WHERE id = ? AND user_id = ? FOR UPDATE",
                (row, index) -> row.getLong(1), id, userId).isEmpty();
    }

    public List<Message> messages(long id) {
        return jdbc.query("SELECT " + MESSAGE_COLUMNS + " FROM conversation_messages WHERE session_id = ? ORDER BY id",
                messageMapper(), id);
    }

    public List<Message> context(long sessionId) {
        return jdbc.query("SELECT " + MESSAGE_COLUMNS
                        + " FROM conversation_messages WHERE session_id = ? ORDER BY id DESC LIMIT 12 FOR UPDATE",
                messageMapper(), sessionId).reversed();
    }

    public Optional<Message> previousUserMessage(long sessionId, String clientId) {
        return jdbc.query("SELECT " + MESSAGE_COLUMNS + """
                 FROM conversation_messages WHERE session_id = ? AND client_message_id = ? AND role = 'USER' FOR UPDATE
                """, messageMapper(), sessionId, clientId).stream().findFirst();
    }

    public Optional<Message> reply(long sessionId, long userMessageId) {
        return jdbc.query("SELECT " + MESSAGE_COLUMNS + """
                 FROM conversation_messages WHERE session_id = ? AND reply_to_message_id = ? AND role = 'ASSISTANT' FOR UPDATE
                """, messageMapper(), sessionId, userMessageId).stream().findFirst();
    }

    public Message insertMessage(long sessionId, String role, String text, String clientId, Long replyTo) {
        var keys = new GeneratedKeyHolder();
        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                    INSERT INTO conversation_messages (session_id, role, text, client_message_id, reply_to_message_id)
                    VALUES (?, ?, ?, ?, ?)
                    """, Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, sessionId);
            statement.setString(2, role);
            statement.setString(3, text);
            statement.setString(4, clientId);
            statement.setObject(5, replyTo, Types.BIGINT);
            return statement;
        }, keys);
        return jdbc.queryForObject("SELECT " + MESSAGE_COLUMNS + " FROM conversation_messages WHERE id = ?",
                messageMapper(), keys.getKey().longValue());
    }

    private RowMapper<Message> messageMapper() {
        return (row, index) -> new Message(row.getLong("id"), row.getString("role"), row.getString("text"),
                Instant.ofEpochSecond(row.getLong("epoch")));
    }
}
