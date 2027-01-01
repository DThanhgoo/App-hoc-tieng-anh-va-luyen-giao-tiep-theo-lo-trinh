package com.englishlearning;

import com.englishlearning.repository.UserRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

@EnabledIfSystemProperty(named = "mysql.integration", matches = "true")
class UserRepositoryMySqlIntegrationTest {

    private static final String DATABASE_URL =
            "jdbc:mysql://127.0.0.1:3307/english_roadmap";
    private static final String DATABASE_USER = "roadmap";
    private static final String FIREBASE_UID = "be04-" + UUID.randomUUID();

    private volatile boolean testDatabaseConnectionOpened;

    @Test
    void concurrentSyncIsIdempotentAndPreservesCustomizedProfile()
            throws Exception {
        var executor = Executors.newFixedThreadPool(2);

        try {
            List<Callable<Long>> syncRequests = List.of(
                    () -> insertOrUpdate(
                            FIREBASE_UID,
                            "first@example.test",
                            "First name"
                    ),
                    () -> insertOrUpdate(
                            FIREBASE_UID,
                            "second@example.test",
                            "Second name"
                    )
            );
            var results = executor.invokeAll(syncRequests);
            Long firstId = results.get(0).get(20, TimeUnit.SECONDS);
            Long secondId = results.get(1).get(20, TimeUnit.SECONDS);

            assertEquals(firstId, secondId);

            try (Connection connection = openConnection();
                 PreparedStatement update = connection.prepareStatement("""
                         UPDATE users
                         SET display_name = ?,
                             daily_goal_minutes = ?,
                             current_level_id = (
                                 SELECT id FROM levels WHERE code = 'A1'
                             )
                         WHERE firebase_uid = ?
                         """)) {
                update.setString(1, "User-edited name");
                update.setInt(2, 45);
                update.setString(3, FIREBASE_UID);
                assertEquals(1, update.executeUpdate());
            }

            Long resyncedId = insertOrUpdate(
                    FIREBASE_UID,
                    "updated@example.test",
                    "Firebase name must not replace the custom name"
            );
            assertEquals(firstId, resyncedId);

            try (Connection connection = openConnection();
                 PreparedStatement query = connection.prepareStatement("""
                         SELECT display_name, email, daily_goal_minutes,
                                (SELECT code FROM levels
                                 WHERE id = current_level_id)
                         FROM users
                         WHERE firebase_uid = ?
                         """)) {
                query.setString(1, FIREBASE_UID);
                try (ResultSet result = query.executeQuery()) {
                    assertTrue(result.next());
                    assertEquals("User-edited name", result.getString(1));
                    assertEquals("updated@example.test", result.getString(2));
                    assertEquals(45, result.getInt(3));
                    assertEquals("A1", result.getString(4));
                }
            }
        } finally {
            executor.shutdownNow();
        }
    }

    @AfterEach
    void removeOnlyTestProfile() throws SQLException {
        if (!testDatabaseConnectionOpened) {
            return;
        }
        try (Connection connection = openConnection();
             PreparedStatement delete = connection.prepareStatement(
                     "DELETE FROM users WHERE firebase_uid = ?"
             )) {
            delete.setString(1, FIREBASE_UID);
            delete.executeUpdate();
        }
    }

    private Long insertOrUpdate(
            String firebaseUid,
            String email,
            String displayName
    ) throws SQLException {
        String jdbcSql = UserRepository.MYSQL_UPSERT_SQL
                .replace(":firebaseUid", "?")
                .replace(":displayName", "?")
                .replace(":email", "?");
        try (Connection connection = openConnection();
             PreparedStatement upsert = connection.prepareStatement(jdbcSql)) {
            upsert.setString(1, firebaseUid);
            upsert.setString(2, displayName);
            upsert.setString(3, email);
            upsert.executeUpdate();
        }

        try (Connection connection = openConnection();
             PreparedStatement query = connection.prepareStatement(
                     "SELECT id FROM users WHERE firebase_uid = ?"
             )) {
            query.setString(1, firebaseUid);
            try (ResultSet result = query.executeQuery()) {
                if (!result.next()) {
                    throw new IllegalStateException(
                            "Upsert completed without a user row"
                    );
                }
                return result.getLong(1);
            }
        }
    }

    private Connection openConnection() throws SQLException {
        String password = System.getenv("MYSQL_PASSWORD");
        if (password == null || password.isBlank()) {
            throw new IllegalStateException(
                    "MYSQL_PASSWORD must be set for MySQL integration tests"
            );
        }
        Connection connection = DriverManager.getConnection(
                DATABASE_URL,
                DATABASE_USER,
                password
        );
        testDatabaseConnectionOpened = true;
        return connection;
    }
}
