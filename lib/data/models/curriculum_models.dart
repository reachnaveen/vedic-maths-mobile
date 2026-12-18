class GradeInfo {
  const GradeInfo({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.emoji,
    required this.tagline,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String emoji;
  final String tagline;

  factory GradeInfo.fromJson(Map<String, dynamic> json) {
    return GradeInfo(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      shortLabel: (json['shortLabel'] ?? json['label'] ?? '').toString(),
      emoji: (json['emoji'] ?? '🌟').toString(),
      tagline: (json['tagline'] ?? '').toString(),
    );
  }
}

class OperationInfo {
  const OperationInfo({
    required this.id,
    required this.label,
    required this.symbol,
    required this.emoji,
    required this.description,
  });

  final String id;
  final String label;
  final String symbol;
  final String emoji;
  final String description;

  factory OperationInfo.fromJson(Map<String, dynamic> json) {
    return OperationInfo(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      emoji: (json['emoji'] ?? '✨').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class MethodBadge {
  const MethodBadge({required this.icon, required this.name});

  final String icon;
  final String name;

  factory MethodBadge.fromJson(Map<String, dynamic>? json) {
    return MethodBadge(
      icon: (json?['icon'] ?? '✨').toString(),
      name: (json?['name'] ?? 'Math Star').toString(),
    );
  }
}

class MethodMeta {
  const MethodMeta({
    required this.id,
    required this.gradeId,
    required this.gradeLabel,
    required this.operation,
    required this.operationLabel,
    required this.topic,
    required this.methodName,
    required this.subtitle,
    required this.difficulty,
    required this.badge,
    required this.visualEngine,
    required this.jsonPath,
    required this.exampleCount,
    required this.exerciseCount,
  });

  final String id;
  final String gradeId;
  final String gradeLabel;
  final String operation;
  final String operationLabel;
  final String topic;
  final String methodName;
  final String subtitle;
  final int difficulty;
  final MethodBadge badge;
  final String visualEngine;
  final String jsonPath;
  final int exampleCount;
  final int exerciseCount;

  factory MethodMeta.fromJson(Map<String, dynamic> json) {
    return MethodMeta(
      id: (json['id'] ?? '').toString(),
      gradeId: (json['gradeId'] ?? '').toString(),
      gradeLabel: (json['gradeLabel'] ?? '').toString(),
      operation: (json['operation'] ?? 'multiply').toString(),
      operationLabel: (json['operationLabel'] ?? '').toString(),
      topic: (json['topic'] ?? '').toString(),
      methodName: (json['methodName'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      difficulty: (json['difficulty'] as num?)?.toInt() ?? 1,
      badge: MethodBadge.fromJson(json['badge'] as Map<String, dynamic>?),
      visualEngine: (json['visualEngine'] ?? 'generic').toString(),
      jsonPath: (json['jsonPath'] ?? '').toString(),
      exampleCount: (json['exampleCount'] as num?)?.toInt() ?? 0,
      exerciseCount: (json['exerciseCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class CurriculumData {
  const CurriculumData({
    required this.title,
    required this.totalMethods,
    required this.totalExamples,
    required this.totalExercises,
    required this.grades,
    required this.operations,
    required this.methods,
  });

  final String title;
  final int totalMethods;
  final int totalExamples;
  final int totalExercises;
  final List<GradeInfo> grades;
  final List<OperationInfo> operations;
  final List<MethodMeta> methods;

  factory CurriculumData.fromJson(Map<String, dynamic> json) {
    final gradesRaw = (json['grades'] as List<dynamic>? ?? const []);
    final opsRaw = (json['operations'] as List<dynamic>? ?? const []);
    final methodsRaw = (json['methods'] as List<dynamic>? ?? const []);

    return CurriculumData(
      title: (json['title'] ?? 'Speed Math Adventure').toString(),
      totalMethods: (json['totalMethods'] as num?)?.toInt() ?? methodsRaw.length,
      totalExamples: (json['totalExamples'] as num?)?.toInt() ?? 0,
      totalExercises: (json['totalExercises'] as num?)?.toInt() ?? 0,
      grades: gradesRaw
          .map((e) => GradeInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      operations: opsRaw
          .map((e) => OperationInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      methods: methodsRaw
          .map((e) => MethodMeta.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MethodStep {
  const MethodStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.tip,
  });

  final int stepNumber;
  final String title;
  final String description;
  final String tip;

  factory MethodStep.fromJson(Map<String, dynamic> json) {
    return MethodStep(
      stepNumber: (json['stepNumber'] as num?)?.toInt() ?? 1,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      tip: (json['tip'] ?? '').toString(),
    );
  }
}

class DragSlot {
  const DragSlot({
    required this.id,
    required this.label,
    required this.expected,
    required this.zoneHint,
  });

  final String id;
  final String label;
  final String expected;
  final String zoneHint;

  factory DragSlot.fromJson(Map<String, dynamic> json) {
    return DragSlot(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      expected: (json['expected'] ?? '').toString(),
      zoneHint: (json['zoneHint'] ?? '').toString(),
    );
  }
}

class DragChallenge {
  const DragChallenge({
    required this.instruction,
    required this.slots,
    required this.tiles,
    required this.celebration,
  });

  final String instruction;
  final List<DragSlot> slots;
  final List<String> tiles;
  final String celebration;

  factory DragChallenge.fromJson(Map<String, dynamic> json) {
    final slotsRaw = (json['slots'] as List<dynamic>? ?? const []);
    final tilesRaw = (json['tiles'] as List<dynamic>? ?? const []);
    return DragChallenge(
      instruction: (json['instruction'] ?? 'Drag the tiles into the matching boxes!').toString(),
      slots: slotsRaw
          .map((e) => DragSlot.fromJson(e as Map<String, dynamic>))
          .toList(),
      tiles: tilesRaw.map((e) => e.toString()).toList(),
      celebration: (json['celebration'] ?? 'Woohoo! You solved it!').toString(),
    );
  }
}

class MethodExample {
  const MethodExample({
    required this.id,
    required this.problem,
    required this.answer,
    required this.visual,
    required this.walkthrough,
    this.dragChallenge,
  });

  final String id;
  final String problem;
  final String answer;
  final Map<String, dynamic> visual;
  final List<String> walkthrough;
  final DragChallenge? dragChallenge;

  factory MethodExample.fromJson(Map<String, dynamic> json) {
    final walkRaw = (json['walkthrough'] as List<dynamic>? ?? const []);
    final dragRaw = json['dragChallenge'] as Map<String, dynamic>?;
    return MethodExample(
      id: (json['id'] ?? '').toString(),
      problem: (json['problem'] ?? '').toString(),
      answer: (json['answer'] ?? '').toString(),
      visual: (json['visual'] as Map<String, dynamic>?) ?? const {},
      walkthrough: walkRaw.map((e) => e.toString()).toList(),
      dragChallenge: dragRaw != null ? DragChallenge.fromJson(dragRaw) : null,
    );
  }
}

class ExerciseItem {
  const ExerciseItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.hint,
    required this.solutionSteps,
    required this.targetSeconds,
    required this.acceptedAnswers,
  });

  final String id;
  final String question;
  final String answer;
  final String hint;
  final List<String> solutionSteps;
  final int targetSeconds;
  final List<String> acceptedAnswers;

  factory ExerciseItem.fromJson(Map<String, dynamic> json) {
    final stepsRaw = (json['solutionSteps'] as List<dynamic>? ?? const []);
    final acceptedRaw = (json['acceptedAnswers'] as List<dynamic>? ?? const []);
    final ans = (json['answer'] ?? '').toString();
    final accepted = acceptedRaw.map((e) => e.toString()).toList();
    if (accepted.isEmpty && ans.isNotEmpty) {
      accepted.add(ans);
    }
    return ExerciseItem(
      id: (json['id'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      answer: ans,
      hint: (json['hint'] ?? '').toString(),
      solutionSteps: stepsRaw.map((e) => e.toString()).toList(),
      targetSeconds: (json['targetSeconds'] as num?)?.toInt() ?? 10,
      acceptedAnswers: accepted,
    );
  }

  bool isCorrectAnswer(String input) {
    final normInput = _normalizeAnswer(input);
    if (normInput.isEmpty) return false;
    for (final a in acceptedAnswers) {
      if (_normalizeAnswer(a) == normInput) return true;
    }
    return _normalizeAnswer(answer) == normInput;
  }

  static String _normalizeAnswer(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(',', '')
        .replaceAll(' ', '')
        .replaceAll('−', '-');
  }
}

class MethodDetail {
  const MethodDetail({
    required this.id,
    required this.gradeId,
    required this.gradeLabel,
    required this.operation,
    required this.operationLabel,
    required this.topic,
    required this.methodName,
    required this.subtitle,
    required this.difficulty,
    required this.badge,
    required this.visualEngine,
    required this.kidIntro,
    required this.steps,
    required this.examples,
    required this.testYourself,
  });

  final String id;
  final String gradeId;
  final String gradeLabel;
  final String operation;
  final String operationLabel;
  final String topic;
  final String methodName;
  final String subtitle;
  final int difficulty;
  final MethodBadge badge;
  final String visualEngine;
  final String kidIntro;
  final List<MethodStep> steps;
  final List<MethodExample> examples;
  final List<ExerciseItem> testYourself;

  factory MethodDetail.fromJson(Map<String, dynamic> json) {
    final stepsRaw = (json['steps'] as List<dynamic>? ?? const []);
    final examplesRaw = (json['examples'] as List<dynamic>? ?? const []);
    final testRaw = (json['testYourself'] as List<dynamic>? ?? const []);

    return MethodDetail(
      id: (json['id'] ?? '').toString(),
      gradeId: (json['gradeId'] ?? '').toString(),
      gradeLabel: (json['gradeLabel'] ?? '').toString(),
      operation: (json['operation'] ?? 'multiply').toString(),
      operationLabel: (json['operationLabel'] ?? '').toString(),
      topic: (json['topic'] ?? '').toString(),
      methodName: (json['methodName'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      difficulty: (json['difficulty'] as num?)?.toInt() ?? 1,
      badge: MethodBadge.fromJson(json['badge'] as Map<String, dynamic>?),
      visualEngine: (json['visualEngine'] ?? 'generic').toString(),
      kidIntro: (json['kidIntro'] ?? '').toString(),
      steps: stepsRaw
          .map((e) => MethodStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      examples: examplesRaw
          .map((e) => MethodExample.fromJson(e as Map<String, dynamic>))
          .toList(),
      testYourself: testRaw
          .map((e) => ExerciseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
