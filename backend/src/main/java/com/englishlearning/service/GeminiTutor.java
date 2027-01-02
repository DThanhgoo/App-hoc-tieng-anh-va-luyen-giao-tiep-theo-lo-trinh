package com.englishlearning.service;

import com.englishlearning.dto.ConversationPayloads.Message;
import com.englishlearning.exception.LearningAccessException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import tools.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

@Component
public class GeminiTutor {
    private static final Pattern EMAIL = Pattern.compile(
            "(?i)[a-z0-9.!#$%&'*+/=?^_{|}~-]+@[a-z0-9.-]+\\.[a-z]{2,}");
    private static final Pattern TOKEN = Pattern.compile(
            "(?i)\\bBearer\\s+[a-z0-9._~+/-]+=*|\\beyJ[a-z0-9_-]+\\.[a-z0-9_-]+\\.[a-z0-9_-]+");

    private final HttpClient http;
    private final ObjectMapper json;
    private final String apiKey;
    private final String model;

    @Autowired
    public GeminiTutor(ObjectMapper json, @Value("${app.ai.gemini.api-key:}") String apiKey,
                       @Value("${app.ai.gemini.model:}") String model) {
        this(json, apiKey, model, HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build());
    }

    GeminiTutor(ObjectMapper json, String apiKey, String model, HttpClient http) {
        this.json = json;
        this.apiKey = apiKey;
        this.model = model;
        this.http = http;
    }

    public String reply(String level, String topic, List<Message> history, String text) {
        if (apiKey.isBlank() || !model.matches("[a-zA-Z0-9_-]+")) {
            throw unavailable();
        }
        var contents = new ArrayList<Map<String, Object>>();
        for (Message message : history) {
            contents.add(turn(message.role().equals("USER") ? "user" : "model", message.text()));
        }
        contents.add(turn("user", text));
        String instruction = "You are an English conversation partner. Use simple English appropriate for CEFR "
                + level + ". Respond in at most three short sentences and ask one follow-up question."
                + (topic == null ? "" : " Practice situation: " + topic + ".");
        var payload = Map.of("contents", contents,
                "systemInstruction", Map.of("parts", List.of(Map.of("text", instruction))),
                "generationConfig", Map.of("maxOutputTokens", 512));
        try {
            var request = HttpRequest.newBuilder(URI.create(
                            "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent"))
                    .timeout(Duration.ofSeconds(15))
                    .header("x-goog-api-key", apiKey)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(payload))).build();
            var response = http.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() == 429) {
                throw new LearningAccessException(HttpStatus.TOO_MANY_REQUESTS, "AI_QUOTA",
                        "Dịch vụ AI đang giới hạn yêu cầu");
            }
            if (response.statusCode() == 503 || response.statusCode() == 504) {
                throw unavailable();
            }
            if (response.statusCode() != 200) {
                throw badResponse();
            }
            var parts = json.readTree(response.body()).path("candidates").path(0).path("content").path("parts");
            var reply = new StringBuilder();
            for (var part : parts) {
                if (!part.path("thought").asBoolean(false) && part.path("text").isString()) {
                    reply.append(part.path("text").asText());
                }
            }
            if (reply.toString().isBlank() || reply.length() > 6000) {
                throw badResponse();
            }
            return reply.toString().strip();
        } catch (IOException exception) {
            throw unavailable();
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
            throw unavailable();
        } catch (tools.jackson.core.JacksonException exception) {
            throw badResponse();
        }
    }

    private Map<String, Object> turn(String role, String text) {
        String sanitized = TOKEN.matcher(EMAIL.matcher(text).replaceAll("[email]")).replaceAll("[token]");
        return Map.of("role", role, "parts", List.of(Map.of("text", sanitized)));
    }

    private LearningAccessException unavailable() {
        return new LearningAccessException(HttpStatus.SERVICE_UNAVAILABLE, "AI_UNAVAILABLE",
                "Dịch vụ AI chưa sẵn sàng");
    }

    private LearningAccessException badResponse() {
        return new LearningAccessException(HttpStatus.BAD_GATEWAY, "AI_UPSTREAM_ERROR",
                "Dịch vụ AI không trả về phản hồi hợp lệ");
    }
}
