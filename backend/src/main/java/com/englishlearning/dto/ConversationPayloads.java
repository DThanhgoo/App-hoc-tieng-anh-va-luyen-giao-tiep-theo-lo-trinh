package com.englishlearning.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

import java.time.Instant;
import java.util.List;

public final class ConversationPayloads {
    private ConversationPayloads() {}

    public record Scenario(long id, String title, String level, String description) {}
    public record Scenarios(List<Scenario> items) {}
    public record Step(long id, int orderIndex, String partnerText, List<String> hints, List<String> expectedResponses) {}
    public record Detail(long id, String title, String level, String description, List<Step> steps) {}
    public record Completion(boolean completed) {}

    public record NewSession(@Positive Long scenarioId) {}
    public record Session(long id, String level, Long scenarioId, Instant createdAt) {}
    public record Message(long id, String role, String text, Instant createdAt) {}
    public record Messages(List<Message> items) {}
    public record NewMessage(@NotBlank String clientMessageId, @NotBlank @Size(max = 2000) String text) {}
    public record Exchange(Message userMessage, Message assistantMessage) {}
}
