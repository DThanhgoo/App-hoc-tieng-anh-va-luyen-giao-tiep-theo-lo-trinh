class ScenarioSummary {
  final int id;
  final String title;
  final String level;
  final String description;

  const ScenarioSummary({
    required this.id,
    required this.title,
    required this.level,
    required this.description,
  });

  factory ScenarioSummary.fromJson(Map<String, dynamic> json) {
    return ScenarioSummary(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String? ?? '').trim(),
      level: (json['level'] as String? ?? '').trim().toUpperCase(),
      description: (json['description'] as String? ?? '').trim(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'level': level,
    'description': description,
  };
}

class ScenarioStep {
  final int id;
  final int orderIndex;
  final String partnerText;
  final List<String> hints;
  final List<String> expectedResponses;

  const ScenarioStep({
    required this.id,
    required this.orderIndex,
    required this.partnerText,
    required this.hints,
    required this.expectedResponses,
  });

  factory ScenarioStep.fromJson(Map<String, dynamic> json) {
    final rawHints = json['hints'];
    final rawExpected = json['expectedResponses'];

    return ScenarioStep(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
      partnerText: (json['partnerText'] as String? ?? '').trim(),
      hints: rawHints is List
          ? rawHints
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
      expectedResponses: rawExpected is List
          ? rawExpected
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'orderIndex': orderIndex,
    'partnerText': partnerText,
    'hints': hints,
    'expectedResponses': expectedResponses,
  };
}

class ScenarioDetail {
  final int id;
  final String title;
  final String level;
  final String description;
  final List<ScenarioStep> steps;

  const ScenarioDetail({
    required this.id,
    required this.title,
    required this.level,
    required this.description,
    required this.steps,
  });

  factory ScenarioDetail.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'];
    final parsedSteps = rawSteps is List
        ? rawSteps
              .whereType<Map<String, dynamic>>()
              .map(ScenarioStep.fromJson)
              .toList()
        : <ScenarioStep>[];
    parsedSteps.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    return ScenarioDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String? ?? '').trim(),
      level: (json['level'] as String? ?? '').trim().toUpperCase(),
      description: (json['description'] as String? ?? '').trim(),
      steps: parsedSteps,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'level': level,
    'description': description,
    'steps': steps.map((s) => s.toJson()).toList(),
  };
}

class ScenarioCompletionResult {
  final bool completed;

  const ScenarioCompletionResult({required this.completed});

  factory ScenarioCompletionResult.fromJson(Map<String, dynamic> json) {
    return ScenarioCompletionResult(completed: json['completed'] == true);
  }
}

String formatLevelLabel(String? level) {
  switch (level?.toUpperCase()) {
    case 'A1':
      return 'A1 Cơ bản';
    case 'A2':
      return 'A2 Sơ trung cấp';
    case 'B1':
      return 'B1 Trung cấp';
    default:
      return level?.isNotEmpty == true ? level!.toUpperCase() : '';
  }
}
