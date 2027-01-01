typedef Json = Map<String, dynamic>;

String field(Json json, String key) {
  final value = (json[key] as String).trim();
  if (value.isEmpty) throw FormatException(key);
  return value;
}

int positive(Object? value) {
  if (value is! int || value < 1) throw const FormatException('ID');
  return value;
}

String levelOf(Object? value) {
  if (!const ['A1', 'A2', 'B1'].contains(value)) {
    throw const FormatException('level');
  }
  return value as String;
}

num percent(Object? value) {
  if (value is! num || !value.isFinite || value < 0 || value > 100) {
    throw const FormatException('percent');
  }
  return value;
}

List<Json> rows(Json json, String key) {
  final list = (json[key] as List).cast<Json>();
  final ids = list.map((item) => positive(item['id'])).toSet();
  if (ids.length != list.length) throw FormatException(key);
  return list;
}

List<Json> ordered(Json json, String key) {
  final list = rows(json, key).toList();
  list.sort(
    (a, b) => (a['orderIndex'] as int).compareTo(b['orderIndex'] as int),
  );
  return list;
}

enum LessonStatus { locked, available, completed }

class LessonSummary {
  final int id;
  final String title;
  final LessonStatus status;
  LessonSummary.fromJson(Json j)
    : id = positive(j['id']),
      title = field(j, 'title'),
      status = switch (j['status']) {
        'LOCKED' => LessonStatus.locked,
        'AVAILABLE' => LessonStatus.available,
        'COMPLETED' => LessonStatus.completed,
        _ => throw const FormatException('status'),
      };
}

class StudyUnit {
  final String title;
  final List<LessonSummary> lessons;
  StudyUnit.fromJson(Json j)
    : title = field(j, 'title'),
      lessons = ordered(j, 'lessons').map(LessonSummary.fromJson).toList();
}

class Roadmap {
  final String level;
  final List<StudyUnit> units;
  Roadmap.fromJson(Json j)
    : level = levelOf(j['level']),
      units = ordered(j, 'units').map(StudyUnit.fromJson).toList();
  LessonSummary? get next => units
      .expand((u) => u.lessons)
      .where((l) => l.status == LessonStatus.available)
      .firstOrNull;
}

class ProgressSummary {
  final StudyProgress progress;
  final Roadmap? map;
  ProgressSummary(this.progress, this.map);
}

class StudyProgress {
  final String level;
  final int completed, total;
  final num percentage;
  StudyProgress.fromJson(Json j)
    : level = levelOf(j['level']),
      completed = j['completedLessons'] as int,
      total = j['totalLessons'] as int,
      percentage = percent(j['completionPercent']) {
    if (completed < 0 || completed > total) {
      throw const FormatException('progress');
    }
  }
}

class Vocabulary {
  final int id;
  final String word, meaning, example;
  Vocabulary.fromJson(Json j)
    : id = positive(j['id']),
      word = field(j, 'word'),
      meaning = field(j, 'meaningVi'),
      example = field(j, 'example');
}

class GrammarPoint {
  final String title, explanation, example;
  GrammarPoint.fromJson(Json j)
    : title = field(j, 'title'),
      explanation = field(j, 'explanationVi'),
      example = field(j, 'example');
}

class LessonDetail {
  final int id, unitId;
  final String title, level;
  final bool hasListening, hasQuiz;
  final List<Vocabulary> words;
  final List<GrammarPoint> grammar;
  LessonDetail.fromJson(Json j)
    : id = positive(j['id']),
      unitId = positive(j['unitId']),
      title = field(j, 'title'),
      level = levelOf(j['level']),
      hasListening = j['hasListening'] as bool,
      hasQuiz = j['hasQuiz'] as bool,
      words = rows(j, 'vocabularies').map(Vocabulary.fromJson).toList(),
      grammar = rows(j, 'grammarPoints').map(GrammarPoint.fromJson).toList();
}
