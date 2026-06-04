import '../../../data/models/habit_model.dart';

abstract class HabitState {}

class HabitInitial extends HabitState {}

class HabitLoading extends HabitState {}

class HabitLoaded extends HabitState {
  final List<HabitModel> habits;
  final List<HabitModel> filteredHabits;
  final String activeFilter;

  HabitLoaded({
    required this.habits,
    required this.filteredHabits,
    this.activeFilter = 'Tümü',
  });

  int get totalStreak => habits.fold(0, (sum, h) => sum + h.currentStreak);

  int get completedToday => habits.where((h) => h.isCompletedToday).length;
}

class HabitError extends HabitState {
  final String message;
  HabitError({required this.message});
}

class HabitOperationSuccess extends HabitState {
  final String message;
  final List<HabitModel> habits;
  HabitOperationSuccess({required this.message, required this.habits});
}
