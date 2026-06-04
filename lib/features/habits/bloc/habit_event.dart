import '../../../data/models/habit_model.dart';

abstract class HabitEvent {}

class HabitLoadRequested extends HabitEvent {
  final String userId;
  HabitLoadRequested({required this.userId});
}

class HabitCreateRequested extends HabitEvent {
  final String userId;
  final String title;
  final String description;
  final String category;
  final String type;
  final String emoji;
  final int targetDays;

  HabitCreateRequested({
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.emoji,
    required this.targetDays,
  });
}

class HabitCompleteRequested extends HabitEvent {
  final String habitId;
  final String userId;
  HabitCompleteRequested({required this.habitId, required this.userId});
}

class HabitDeleteRequested extends HabitEvent {
  final String habitId;
  HabitDeleteRequested({required this.habitId});
}

class HabitFilterChanged extends HabitEvent {
  final String filter;
  HabitFilterChanged({required this.filter});
}
