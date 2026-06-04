class HabitLogModel {
  final String id;
  final String habitId;
  final String userId;
  final DateTime completedAt;
  final String? note;

  const HabitLogModel({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.completedAt,
    this.note,
  });

  factory HabitLogModel.fromJson(Map<String, dynamic> json) => HabitLogModel(
    id: json['id'] ?? '',
    habitId: json['habit_id'] ?? '',
    userId: json['user_id'] ?? '',
    completedAt: DateTime.parse(
      json['completed_at'] ?? DateTime.now().toIso8601String(),
    ),
    note: json['note'],
  );

  Map<String, dynamic> toJson() => {
    'habit_id': habitId,
    'user_id': userId,
    'completed_at': completedAt.toIso8601String(),
    'note': note,
  };
}
