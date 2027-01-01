package com.englishlearning.repository;

import com.englishlearning.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {

    String MYSQL_UPSERT_SQL = """
            INSERT INTO users (firebase_uid, display_name, email)
            VALUES (:firebaseUid, :displayName, :email) AS incoming
            ON DUPLICATE KEY UPDATE email = incoming.email
            """;

    Optional<User> findByFirebaseUid(String firebaseUid);

    @Modifying(clearAutomatically = true, flushAutomatically = true)
    @Query(value = MYSQL_UPSERT_SQL, nativeQuery = true)
    int upsertFromFirebase(
            @Param("firebaseUid") String firebaseUid,
            @Param("displayName") String displayName,
            @Param("email") String email
    );

    void deleteByFirebaseUid(String firebaseUid);
}
