package com.englishlearning.controller;

import com.englishlearning.dto.ConversationPayloads.Completion;
import com.englishlearning.dto.ConversationPayloads.Detail;
import com.englishlearning.dto.ConversationPayloads.Exchange;
import com.englishlearning.dto.ConversationPayloads.Messages;
import com.englishlearning.dto.ConversationPayloads.NewMessage;
import com.englishlearning.dto.ConversationPayloads.NewSession;
import com.englishlearning.dto.ConversationPayloads.Scenarios;
import com.englishlearning.dto.ConversationPayloads.Session;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.ConversationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class ConversationController {
    private final ConversationService conversations;

    public ConversationController(ConversationService conversations) {
        this.conversations = conversations;
    }

    @GetMapping("/scenarios")
    public Scenarios scenarios(@AuthenticationPrincipal FirebasePrincipal principal) {
        return conversations.scenarios(principal.uid());
    }

    @GetMapping("/scenarios/{id}")
    public Detail scenario(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long id) {
        return conversations.scenario(principal.uid(), id);
    }

    @PostMapping("/scenarios/{id}/complete")
    public Completion complete(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long id) {
        return conversations.complete(principal.uid(), id);
    }

    @PostMapping("/conversations")
    @ResponseStatus(HttpStatus.CREATED)
    public Session create(@AuthenticationPrincipal FirebasePrincipal principal,
                          @Valid @RequestBody(required = false) NewSession request) {
        return conversations.create(principal.uid(), request == null ? null : request.scenarioId());
    }

    @GetMapping("/conversations/{id}/messages")
    public Messages messages(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long id) {
        return conversations.messages(principal.uid(), id);
    }

    @PostMapping("/conversations/{id}/messages")
    @ResponseStatus(HttpStatus.CREATED)
    public Exchange send(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long id,
                         @Valid @RequestBody NewMessage request) {
        return conversations.send(principal.uid(), id, request);
    }
}
