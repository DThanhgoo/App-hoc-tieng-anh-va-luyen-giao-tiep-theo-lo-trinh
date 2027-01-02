package com.englishlearning.service;

import com.englishlearning.dto.ConversationPayloads.Completion;
import com.englishlearning.dto.ConversationPayloads.Detail;
import com.englishlearning.dto.ConversationPayloads.Exchange;
import com.englishlearning.dto.ConversationPayloads.Message;
import com.englishlearning.dto.ConversationPayloads.Messages;
import com.englishlearning.dto.ConversationPayloads.NewMessage;
import com.englishlearning.dto.ConversationPayloads.Scenario;
import com.englishlearning.dto.ConversationPayloads.Scenarios;
import com.englishlearning.dto.ConversationPayloads.Session;
import com.englishlearning.entity.Level;
import com.englishlearning.entity.User;
import com.englishlearning.exception.LearningAccessException;
import com.englishlearning.exception.ProfileValidationException;
import com.englishlearning.exception.ResourceNotFoundException;
import com.englishlearning.repository.ConversationRepository;
import com.englishlearning.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;
import java.util.UUID;

@Service
@Transactional(readOnly = true)
public class ConversationService {
    private final ConversationRepository conversations;
    private final UserRepository users;
    private final GeminiTutor tutor;

    public ConversationService(ConversationRepository conversations, UserRepository users, GeminiTutor tutor) {
        this.conversations = conversations;
        this.users = users;
        this.tutor = tutor;
    }

    public Scenarios scenarios(String uid) {
        return new Scenarios(conversations.scenarios(requireLevel(user(uid)).getId()));
    }

    public Detail scenario(String uid, long id) {
        var scenario = scenarioForLevel(id, requireLevel(user(uid)));
        return new Detail(scenario.id(), scenario.title(), scenario.level(), scenario.description(), conversations.steps(id));
    }

    @Transactional
    public Completion complete(String uid, long id) {
        User user = user(uid);
        scenarioForLevel(id, requireLevel(user));
        conversations.complete(user.getId(), id);
        return new Completion(true);
    }

    @Transactional
    public Session create(String uid, Long scenarioId) {
        User user = user(uid);
        Level level = requireLevel(user);
        if (scenarioId != null) {
            scenarioForLevel(scenarioId, level);
        }
        return session(conversations.createSession(user.getId(), level.getId(), scenarioId), user.getId());
    }

    public Messages messages(String uid, long id) {
        session(id, user(uid).getId());
        return new Messages(conversations.messages(id));
    }

    @Transactional
    public Exchange send(String uid, long id, NewMessage request) {
        long userId = user(uid).getId();
        String clientId = clientId(request.clientMessageId());
        String text = request.text().strip();
        if (!conversations.lockSession(id, userId)) {
            throw missingSession();
        }
        Session session = session(id, userId);
        var previous = conversations.previousUserMessage(id, clientId);
        if (previous.isPresent()) {
            var message = previous.get();
            if (!message.text().equals(text)) {
                throw conflict("ID tin nhắn đã được dùng với nội dung khác");
            }
            return new Exchange(message, conversations.reply(id, message.id())
                    .orElseThrow(() -> conflict("Tin nhắn chưa có phản hồi")));
        }

        String topic = session.scenarioId() == null ? null
                : conversations.scenario(session.scenarioId()).map(Scenario::title).orElse(null);
        String reply = tutor.reply(session.level(), topic, conversations.context(id), text);
        Message sent = conversations.insertMessage(id, "USER", text, clientId, null);
        Message answer = conversations.insertMessage(id, "ASSISTANT", reply, null, sent.id());
        return new Exchange(sent, answer);
    }

    private Scenario scenarioForLevel(long id, Level level) {
        var scenario = conversations.scenario(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy kịch bản"));
        if (!level.getCode().equals(scenario.level())) {
            throw new LearningAccessException(HttpStatus.FORBIDDEN, "SCENARIO_FORBIDDEN",
                    "Kịch bản không thuộc trình độ hiện tại");
        }
        return scenario;
    }

    private User user(String uid) {
        return users.findByFirebaseUid(uid)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy hồ sơ người dùng"));
    }

    private Level requireLevel(User user) {
        if (user.getCurrentLevel() == null) {
            throw new LearningAccessException(HttpStatus.CONFLICT, "LEVEL_REQUIRED", "Cần chọn trình độ trước");
        }
        return user.getCurrentLevel();
    }

    private Session session(long id, long userId) {
        return conversations.session(id, userId).orElseThrow(this::missingSession);
    }

    private ResourceNotFoundException missingSession() {
        return new ResourceNotFoundException("Không tìm thấy phiên hội thoại");
    }

    private LearningAccessException conflict(String message) {
        return new LearningAccessException(HttpStatus.CONFLICT, "MESSAGE_CONFLICT", message);
    }

    private String clientId(String raw) {
        try {
            String canonical = UUID.fromString(raw).toString();
            if (canonical.equalsIgnoreCase(raw)) {
                return canonical;
            }
        } catch (IllegalArgumentException ignored) {
            // Map malformed UUIDs to the standard validation response.
        }
        throw new ProfileValidationException(Map.of("clientMessageId", "Cần cung cấp UUID hợp lệ"));
    }
}
