class ListeningOption {
  final int id;
  final String text;

  const ListeningOption({required this.id, required this.text});

  factory ListeningOption.fromJson(Map<String, dynamic> json) {
    return ListeningOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      text: (json['text'] as String? ?? '').trim(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'text': text};
}

class ListeningQuestion {
  final int id;
  final String type;
  final String prompt;
  final String spokenText;
  final List<ListeningOption> options;

  const ListeningQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    required this.spokenText,
    required this.options,
  });

  factory ListeningQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return ListeningQuestion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: (json['type'] as String? ?? 'SINGLE_CHOICE').trim().toUpperCase(),
      prompt: (json['prompt'] as String? ?? '').trim(),
      spokenText: (json['spokenText'] as String? ?? '').trim(),
      options: rawOptions is List
          ? rawOptions
                .whereType<Map<String, dynamic>>()
                .map(ListeningOption.fromJson)
                .toList()
          : const [],
    );
  }
}

class ListeningAnswerSubmission {
  final int questionId;
  final int optionId;

  const ListeningAnswerSubmission({
    required this.questionId,
    required this.optionId,
  });

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'optionId': optionId,
  };
}

class ListeningResult {
  final int attemptId;
  final int correctCount;
  final int totalQuestions;
  final int scorePercent;

  const ListeningResult({
    required this.attemptId,
    required this.correctCount,
    required this.totalQuestions,
    required this.scorePercent,
  });

  int get incorrectCount =>
      (totalQuestions - correctCount).clamp(0, totalQuestions);

  factory ListeningResult.fromJson(Map<String, dynamic> json) {
    return ListeningResult(
      attemptId: (json['attemptId'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
    );
  }
}
