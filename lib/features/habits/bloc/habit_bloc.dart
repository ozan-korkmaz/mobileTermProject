import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../../data/models/habit_model.dart';
import '../../../core/logger/app_logger.dart';
import '../../../shared/services/notification_service.dart';
import 'habit_event.dart';
import 'habit_state.dart';

class HabitBloc extends Bloc<HabitEvent, HabitState> {
  final HabitRepository _habitRepository;

  HabitBloc({required HabitRepository habitRepository})
    : _habitRepository = habitRepository,
      super(HabitInitial()) {
    on<HabitLoadRequested>(_onLoadRequested);
    on<HabitCreateRequested>(_onCreateRequested);
    on<HabitCompleteRequested>(_onCompleteRequested);
    on<HabitDeleteRequested>(_onDeleteRequested);
    on<HabitFilterChanged>(_onFilterChanged);
  }

  List<HabitModel> _allHabits = [];

  Future<void> _onLoadRequested(
    HabitLoadRequested event,
    Emitter<HabitState> emit,
  ) async {
    emit(HabitLoading());
    try {
      _allHabits = await _habitRepository.getHabits(event.userId);
      emit(HabitLoaded(habits: _allHabits, filteredHabits: _allHabits));
    } catch (e) {
      AppLogger.error('Alışkanlık yükleme hatası: $e', tag: 'HABIT_BLOC');
      emit(HabitError(message: 'Alışkanlıklar yüklenemedi'));
    }
  }

  Future<void> _onCreateRequested(
    HabitCreateRequested event,
    Emitter<HabitState> emit,
  ) async {
    try {
      final habit = await _habitRepository.createHabit(
        userId: event.userId,
        title: event.title,
        description: event.description,
        category: event.category,
        type: event.type,
        emoji: event.emoji,
        targetDays: event.targetDays,
      );
      _allHabits = [habit, ..._allHabits];
      await NotificationService.instance.scheduleHabitReminder(
        habitId: habit.id,
        habitTitle: habit.title,
      );
      emit(HabitLoaded(habits: _allHabits, filteredHabits: _allHabits));
    } catch (e) {
      AppLogger.error('Alışkanlık oluşturma hatası: $e', tag: 'HABIT_BLOC');
      emit(HabitError(message: 'Alışkanlık oluşturulamadı'));
    }
  }

  Future<void> _onCompleteRequested(
    HabitCompleteRequested event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await _habitRepository.completeHabit(event.habitId, event.userId);
      final index = _allHabits.indexWhere((h) => h.id == event.habitId);
      if (index != -1) {
        final updated = _allHabits[index].copyWith(
          currentStreak: _allHabits[index].currentStreak + 1,
          lastCompletedAt: DateTime.now(),
        );
        _allHabits[index] = updated;
      }
      emit(
        HabitLoaded(
          habits: _allHabits,
          filteredHabits: _applyFilter(
            state is HabitLoaded ? (state as HabitLoaded).activeFilter : 'Tümü',
          ),
        ),
      );
    } catch (e) {
      AppLogger.error('Alışkanlık tamamlama hatası: $e', tag: 'HABIT_BLOC');
      emit(HabitError(message: 'Alışkanlık tamamlanamadı'));
    }
  }

  Future<void> _onDeleteRequested(
    HabitDeleteRequested event,
    Emitter<HabitState> emit,
  ) async {
    try {
      await _habitRepository.deleteHabit(event.habitId);
      _allHabits.removeWhere((h) => h.id == event.habitId);
      await NotificationService.instance.cancelNotification(
        event.habitId.hashCode,
      );
      emit(HabitLoaded(habits: _allHabits, filteredHabits: _allHabits));
    } catch (e) {
      AppLogger.error('Alışkanlık silme hatası: $e', tag: 'HABIT_BLOC');
      emit(HabitError(message: 'Alışkanlık silinemedi'));
    }
  }

  void _onFilterChanged(HabitFilterChanged event, Emitter<HabitState> emit) {
    final filtered = _applyFilter(event.filter);
    emit(
      HabitLoaded(
        habits: _allHabits,
        filteredHabits: filtered,
        activeFilter: event.filter,
      ),
    );
  }

  List<HabitModel> _applyFilter(String filter) {
    if (filter == 'Tümü') return _allHabits;
    if (filter == 'Bırakmak İstiyorum') {
      return _allHabits.where((h) => h.type == 'quit').toList();
    }
    if (filter == 'Edinmek İstiyorum') {
      return _allHabits.where((h) => h.type == 'build').toList();
    }
    return _allHabits.where((h) => h.category == filter).toList();
  }
}
