class ProgressModel {
  const ProgressModel({
    this.methodStars = const {},
    this.dragCompleted = const {},
    this.stepCompleted = const {},
    this.bestTimes = const {},
    this.soundEnabled = true,
    this.jinglesEnabled = true,
    this.jingleStyle = 'adventure',
    this.voiceEnabled = true,
    this.voicePersona = 'pip',
    this.buddyAvatar = 'owl',
    this.bgTheme = 'meadow',
    this.customBgTop = 0xFFBAE6FD,
    this.customBgBottom = 0xFFFBCFE8,
    this.defaultSpeed = 'normal',
    this.lastMethodId = 'ch01-m1',
  });

  final Map<String, int> methodStars;
  final Map<String, bool> dragCompleted;
  final Map<String, bool> stepCompleted;
  final Map<String, int> bestTimes;
  final bool soundEnabled;
  final bool jinglesEnabled;
  final String jingleStyle; // 'adventure' | 'magic' | 'arcade'
  final bool voiceEnabled;
  final String voicePersona; // 'pip' | 'robocalc' | 'sparkle'
  final String buddyAvatar; // 'owl' | 'fox' | 'panda' | 'unicorn' | 'dino' | 'robot'
  final String bgTheme; // 'meadow' | 'space' | 'ocean' | 'candy' | 'jungle' | 'custom'
  final int customBgTop;
  final int customBgBottom;
  final String defaultSpeed; // 'slow' | 'normal' | 'fast'
  final String lastMethodId;

  int get totalStars => methodStars.values.fold(0, (sum, s) => sum + s);
  int get completedCount => methodStars.values.where((s) => s > 0).length;

  ProgressModel copyWith({
    Map<String, int>? methodStars,
    Map<String, bool>? dragCompleted,
    Map<String, bool>? stepCompleted,
    Map<String, int>? bestTimes,
    bool? soundEnabled,
    bool? jinglesEnabled,
    String? jingleStyle,
    bool? voiceEnabled,
    String? voicePersona,
    String? buddyAvatar,
    String? bgTheme,
    int? customBgTop,
    int? customBgBottom,
    String? defaultSpeed,
    String? lastMethodId,
  }) {
    return ProgressModel(
      methodStars: methodStars ?? this.methodStars,
      dragCompleted: dragCompleted ?? this.dragCompleted,
      stepCompleted: stepCompleted ?? this.stepCompleted,
      bestTimes: bestTimes ?? this.bestTimes,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      jinglesEnabled: jinglesEnabled ?? this.jinglesEnabled,
      jingleStyle: jingleStyle ?? this.jingleStyle,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      voicePersona: voicePersona ?? this.voicePersona,
      buddyAvatar: buddyAvatar ?? this.buddyAvatar,
      bgTheme: bgTheme ?? this.bgTheme,
      customBgTop: customBgTop ?? this.customBgTop,
      customBgBottom: customBgBottom ?? this.customBgBottom,
      defaultSpeed: defaultSpeed ?? this.defaultSpeed,
      lastMethodId: lastMethodId ?? this.lastMethodId,
    );
  }

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    final starsRaw = (json['methodStars'] as Map<String, dynamic>? ?? const {});
    final dragRaw = (json['dragCompleted'] as Map<String, dynamic>? ?? const {});
    final stepRaw = (json['stepCompleted'] as Map<String, dynamic>? ?? const {});
    final timesRaw = (json['bestTimes'] as Map<String, dynamic>? ?? const {});

    return ProgressModel(
      methodStars: starsRaw.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0)),
      dragCompleted: dragRaw.map((k, v) => MapEntry(k, v == true)),
      stepCompleted: stepRaw.map((k, v) => MapEntry(k, v == true)),
      bestTimes: timesRaw.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0)),
      soundEnabled: json['soundEnabled'] != false,
      jinglesEnabled: json['jinglesEnabled'] != false,
      jingleStyle: (json['jingleStyle'] ?? 'adventure').toString(),
      voiceEnabled: json['voiceEnabled'] != false,
      voicePersona: (json['voicePersona'] ?? 'pip').toString(),
      buddyAvatar: (json['buddyAvatar'] ?? 'owl').toString(),
      bgTheme: (json['bgTheme'] ?? 'meadow').toString(),
      customBgTop: (json['customBgTop'] as num?)?.toInt() ?? 0xFFBAE6FD,
      customBgBottom: (json['customBgBottom'] as num?)?.toInt() ?? 0xFFFBCFE8,
      defaultSpeed: (json['defaultSpeed'] ?? 'normal').toString(),
      lastMethodId: (json['lastMethodId'] ?? 'ch01-m1').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'methodStars': methodStars,
      'dragCompleted': dragCompleted,
      'stepCompleted': stepCompleted,
      'bestTimes': bestTimes,
      'soundEnabled': soundEnabled,
      'jinglesEnabled': jinglesEnabled,
      'jingleStyle': jingleStyle,
      'voiceEnabled': voiceEnabled,
      'voicePersona': voicePersona,
      'buddyAvatar': buddyAvatar,
      'bgTheme': bgTheme,
      'customBgTop': customBgTop,
      'customBgBottom': customBgBottom,
      'defaultSpeed': defaultSpeed,
      'lastMethodId': lastMethodId,
    };
  }
}
