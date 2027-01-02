package com.englishlearning.controller;

import com.englishlearning.dto.ExercisePayloads.ListeningResult;
import com.englishlearning.dto.ExercisePayloads.Questions;
import com.englishlearning.dto.ExercisePayloads.QuizResult;
import com.englishlearning.dto.ExercisePayloads.Scope;
import com.englishlearning.dto.ExercisePayloads.Submission;
import com.englishlearning.security.FirebasePrincipal;
import com.englishlearning.service.ExerciseService;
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
@RequestMapping("/api/v1/lessons/{lessonId}")
public class ExerciseController {
    private final ExerciseService exercises;

    public ExerciseController(ExerciseService exercises) {
        this.exercises = exercises;
    }

    @GetMapping("/quiz")
    public Questions quiz(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long lessonId) {
        return exercises.questions(principal.uid(), lessonId, Scope.QUIZ);
    }

    @PostMapping("/attempts")
    @ResponseStatus(HttpStatus.CREATED)
    public QuizResult submitQuiz(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long lessonId,
                                 @Valid @RequestBody Submission submission) {
        return exercises.submitQuiz(principal.uid(), lessonId, submission);
    }

    @GetMapping("/listening")
    public Questions listening(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long lessonId) {
        return exercises.questions(principal.uid(), lessonId, Scope.LISTENING);
    }

    @PostMapping("/listening-attempts")
    @ResponseStatus(HttpStatus.CREATED)
    public ListeningResult submitListening(@AuthenticationPrincipal FirebasePrincipal principal, @PathVariable long lessonId,
                                           @Valid @RequestBody Submission submission) {
        return exercises.submitListening(principal.uid(), lessonId, submission);
    }
}
