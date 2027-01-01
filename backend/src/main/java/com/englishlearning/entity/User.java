package com.englishlearning.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import org.hibernate.annotations.DynamicUpdate;

import java.time.LocalDateTime;

@Entity
@DynamicUpdate
@Table(name = "users")
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "firebase_uid", nullable = false, unique = true, length = 128)
    private String firebaseUid;

    @Column(name = "display_name", nullable = false, length = 120)
    private String displayName;

    @Column(length = 255)
    private String email;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "current_level_id")
    private Level currentLevel;

    @Column(name = "daily_goal_minutes", nullable = false)
    private Integer dailyGoalMinutes = 15;

    @Column(name = "created_at", insertable = false, updatable = false)
    private LocalDateTime createdAt;

    protected User() {
    }

    public void updateProfile(String displayName, Integer dailyGoalMinutes) {
        if (displayName != null) {
            this.displayName = displayName;
        }
        if (dailyGoalMinutes != null) {
            this.dailyGoalMinutes = dailyGoalMinutes;
        }
    }

    public void selectLevel(Level level) {
        this.currentLevel = level;
    }

    public Long getId() {
        return id;
    }

    public String getFirebaseUid() {
        return firebaseUid;
    }

    public String getDisplayName() {
        return displayName;
    }

    public String getEmail() {
        return email;
    }

    public Level getCurrentLevel() {
        return currentLevel;
    }

    public Integer getDailyGoalMinutes() {
        return dailyGoalMinutes;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
}
