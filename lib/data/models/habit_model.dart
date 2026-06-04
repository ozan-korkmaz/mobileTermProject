class HabitModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String type; // 'quit' veya 'build'
  final String emoji;
  final int currentStreak;
  final int longestStreak;
  final int targetDays;
  final DateTime createdAt;
  final DateTime? lastCompletedAt;
  final bool isActive;
  final List<DateTime> completedDates;

  const HabitModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.emoji,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.targetDays = 21,
    required this.createdAt,
    this.lastCompletedAt,
    this.isActive = true,
    this.completedDates = const [],
  });

  bool get isQuitType => type == 'quit';
  bool get isBuildType => type == 'build';

  bool get isCompletedToday {
    if (lastCompletedAt == null) return false;
    final now = DateTime.now();
    return lastCompletedAt!.year == now.year &&
        lastCompletedAt!.month == now.month &&
        lastCompletedAt!.day == now.day;
  }

  factory HabitModel.fromJson(Map<String, dynamic> json) => HabitModel(
    id: json['id'] ?? '',
    userId: json['user_id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    category: json['category'] ?? 'Diğer',
    type: json['type'] ?? 'build',
    emoji: json['emoji'] ?? '⭐',
    currentStreak: json['current_streak'] ?? 0,
    longestStreak: json['longest_streak'] ?? 0,
    targetDays: json['target_days'] ?? 21,
    createdAt: DateTime.parse(
      json['created_at'] ?? DateTime.now().toIso8601String(),
    ),
    lastCompletedAt: json['last_completed_at'] != null
        ? DateTime.parse(json['last_completed_at'])
        : null,
    isActive: json['is_active'] ?? true,
    completedDates: [],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'description': description,
    'category': category,
    'type': type,
    'emoji': emoji,
    'current_streak': currentStreak,
    'longest_streak': longestStreak,
    'target_days': targetDays,
    'created_at': createdAt.toIso8601String(),
    'last_completed_at': lastCompletedAt?.toIso8601String(),
    'is_active': isActive,
  };

  HabitModel copyWith({
    String? title,
    String? description,
    String? category,
    String? emoji,
    int? currentStreak,
    int? longestStreak,
    int? targetDays,
    DateTime? lastCompletedAt,
    bool? isActive,
    List<DateTime>? completedDates,
  }) => HabitModel(
    id: id,
    userId: userId,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    type: type,
    emoji: emoji ?? this.emoji,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    targetDays: targetDays ?? this.targetDays,
    createdAt: createdAt,
    lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
    isActive: isActive ?? this.isActive,
    completedDates: completedDates ?? this.completedDates,
  );
}
