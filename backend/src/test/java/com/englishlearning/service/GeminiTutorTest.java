package com.englishlearning.service;

import com.englishlearning.exception.LearningAccessException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.mockito.ArgumentCaptor;
import tools.jackson.databind.ObjectMapper;

import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpTimeoutException;
import java.time.Duration;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class GeminiTutorTest {
    private final HttpClient client = mock(HttpClient.class);
    private final GeminiTutor tutor = new GeminiTutor(new ObjectMapper(), "test-key", "test-model", client);

    @Test
    void requestsGeminiAndReturnsVisibleText() throws Exception {
        stubResponse(200, """
                {"candidates":[{"content":{"parts":[{"thought":true,"text":"internal"},{"text":"Hello!"}]}}]}
                """);
        assertEquals("Hello!", tutor.reply("A1", null, List.of(), "Hi"));
        var request = ArgumentCaptor.forClass(HttpRequest.class);
        verify(client).send(request.capture(), any());
        assertEquals("POST", request.getValue().method());
        assertEquals("/v1beta/models/test-model:generateContent", request.getValue().uri().getPath());
        assertEquals("test-key", request.getValue().headers().firstValue("x-goog-api-key").orElseThrow());
        assertEquals(Duration.ofSeconds(15), request.getValue().timeout().orElseThrow());
    }

    @ParameterizedTest
    @CsvSource({"429,429,AI_QUOTA", "401,502,AI_UPSTREAM_ERROR", "503,503,AI_UNAVAILABLE",
            "200,502,AI_UPSTREAM_ERROR"})
    void mapsUpstreamErrors(int upstream, int status, String code) throws Exception {
        stubResponse(upstream, "{}");
        var failure = assertThrows(LearningAccessException.class, () -> tutor.reply("A1", null, List.of(), "Hi"));
        assertEquals(status, failure.getStatus().value());
        assertEquals(code, failure.getCode());
    }

    @Test
    void mapsTimeoutToUnavailable() throws Exception {
        when(client.send(any(), any())).thenThrow(new HttpTimeoutException("Test timeout"));
        var failure = assertThrows(LearningAccessException.class, () -> tutor.reply("A1", null, List.of(), "Hi"));
        assertEquals(503, failure.getStatus().value());
    }

    @SuppressWarnings("unchecked")
    private void stubResponse(int status, String body) throws Exception {
        HttpResponse<String> response = mock(HttpResponse.class);
        when(response.statusCode()).thenReturn(status);
        when(response.body()).thenReturn(body);
        when(client.<String>send(any(), any())).thenReturn(response);
    }
}
