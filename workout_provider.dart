import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../models/workout_session_model.dart';
import '../services/workout_service.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/cache_manager.dart';

class WorkoutProvider extends ChangeNotifier {
  List<WorkoutModel> _workouts = [];
  List<WorkoutSession> _workoutHistory = [];
  List<WorkoutSession> _thisWeekWorkouts = [];
  int _totalWorkouts = 0;
  int _streak = 0;
  int _totalCalories = 0;
  double _avgDuration = 0;
  bool _isLoading = false;
  bool _isInitialized = false;
  DateTime? _lastDataSync;
  WorkoutModel? _activeWorkout;
  final Logger _logger = Logger();
  final CacheManager _cacheManager = CacheManager();

  // Getters
  List<WorkoutModel> get workouts => List.unmodifiable(_workouts);
  List<WorkoutSession> get workoutHistory => _workoutHistory;
  List<WorkoutSession> get thisWeekWorkouts => _thisWeekWorkouts;
  int get totalWorkouts => _totalWorkouts;
  int get streak => _streak;
  int get totalCalories => _totalCalories;
  double get avgDuration => _avgDuration;
  bool get isLoading => _isLoading;
  DateTime? get lastDataSync => _lastDataSync;
  WorkoutModel? get activeWorkout => _activeWorkout;
  int get availableWorkoutCount => _workouts.length;
  int get totalPlannedMinutes =>
      _workouts.fold<int>(0, (total, workout) => total + workout.duration);
  int get totalPlannedExercises =>
      _workouts.fold<int>(0, (total, workout) => total + workout.exercises.length);
  List<WorkoutSession> get recentWorkoutHistory {
    final sortedHistory = List<WorkoutSession>.from(_workoutHistory);
    sortedHistory.sort((a, b) => b.startTime.compareTo(a.startTime));
    return sortedHistory;
  }

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    _isInitialized = true;
    await loadWorkoutData(forceRefresh: true);
  }

  // Check if data needs refresh
  bool get shouldRefreshData {
    if (_lastDataSync == null) return true;
    return DateTime.now().difference(_lastDataSync!) > const Duration(minutes: 5);
  }

  // Load all data
  Future<void> loadWorkoutData({bool forceRefresh = false}) async {
    if (_isLoading) {
      return;
    }

    if (!forceRefresh && !shouldRefreshData) {
      _logger.info('Using cached workout data');
      return;
    }

    _logger.info('Loading workout data');
    _isLoading = true;
    notifyListeners();

    try {
      _workouts = await WorkoutService.getSavedWorkouts();
      _workoutHistory = await WorkoutService.getWorkoutHistory();
      _workoutHistory.sort((a, b) => b.startTime.compareTo(a.startTime));
      _thisWeekWorkouts = await WorkoutService.getThisWeekWorkouts();
      _totalWorkouts = await WorkoutService.getTotalWorkoutsCompleted();
      _streak = await WorkoutService.calculateStreak();
      _totalCalories = await WorkoutService.getTotalCaloriesBurned();
      _avgDuration = await WorkoutService.getAverageWorkoutDuration();
      
      _lastDataSync = DateTime.now();
      
      // Cache the data
      _cacheManager.set(
        'workout_stats',
        {
          'total_workouts': _totalWorkouts,
          'streak': _streak,
          'total_calories': _totalCalories,
          'avg_duration': _avgDuration,
        },
        duration: const Duration(hours: 1),
      );

      _logger.info('Workout data loaded successfully');
    } catch (e) {
      _logger.error('Error loading workout data', e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addWorkout({
    required String name,
    required String description,
    required int duration,
    required int difficulty,
    required List<String> exercises,
  }) async {
    final workout = WorkoutModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      duration: duration,
      difficulty: difficulty,
      imageUrl: '',
      exercises: exercises,
    );

    final updatedWorkouts = [..._workouts, workout];
    final success = await WorkoutService.saveWorkouts(updatedWorkouts);
    if (!success) {
      _logger.warning('Failed to persist added workout');
      return false;
    }

    _workouts = updatedWorkouts;
    _lastDataSync = DateTime.now();
    notifyListeners();
    return true;
  }

  Future<bool> deleteWorkout(String workoutId) async {
    final updatedWorkouts =
        _workouts.where((workout) => workout.id != workoutId).toList();

    if (updatedWorkouts.length == _workouts.length) {
      return false;
    }

    final success = await WorkoutService.saveWorkouts(updatedWorkouts);
    if (!success) {
      _logger.warning('Failed to persist deleted workout');
      return false;
    }

    _workouts = updatedWorkouts;
    if (_activeWorkout?.id == workoutId) {
      _activeWorkout = null;
    }
    _lastDataSync = DateTime.now();
    notifyListeners();
    return true;
  }

  WorkoutModel? getWorkoutById(String workoutId) {
    for (final workout in _workouts) {
      if (workout.id == workoutId) {
        return workout;
      }
    }
    return null;
  }

  void selectWorkoutById(String workoutId) {
    _activeWorkout = getWorkoutById(workoutId);
    notifyListeners();
  }

  void selectWorkout(WorkoutModel? workout) {
    _activeWorkout = workout;
    notifyListeners();
  }

  // Complete a workout
  Future<bool> completeWorkout({
    required String workoutId,
    required String workoutName,
    required int durationSeconds,
    required int caloriesBurned,
    List<ExerciseSet>? exerciseSets,
  }) async {
    final selectedWorkout = getWorkoutById(workoutId) ?? _activeWorkout;
    final resolvedWorkoutId = workoutId.isNotEmpty
        ? workoutId
        : (selectedWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString());
    final resolvedWorkoutName = workoutName.isNotEmpty
        ? workoutName
        : (selectedWorkout?.name ?? 'Workout');

    _logger.info('Completing workout: $resolvedWorkoutName');
    try {
      final session = WorkoutSession(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        workoutId: resolvedWorkoutId,
        workoutName: resolvedWorkoutName,
        startTime: DateTime.now(),
        endTime: DateTime.now(),
        durationSeconds: durationSeconds,
        caloriesBurned: caloriesBurned,
        completed: true,
        exerciseSets: exerciseSets ?? [],
      );

      final success = await WorkoutService.addWorkoutHistory(session);
      if (success) {
        _logger.info('Workout completed and saved successfully');
        await loadWorkoutData(forceRefresh: true);
      } else {
        _logger.warning('Failed to save workout');
      }
      return success;
    } catch (e) {
      _logger.error('Error completing workout', e);
      return false;
    }
  }

  // Get today's stats
  Future<Map<String, dynamic>> getTodayStats() async {
    _logger.info('Fetching today\'s stats');
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final todayWorkouts = _workoutHistory.where((workout) {
        return workout.completed &&
            workout.startTime.isAfter(startOfDay) &&
            workout.startTime.isBefore(endOfDay);
      }).toList();
      final totalCals = todayWorkouts.fold<int>(
        0,
        (total, w) => total + w.caloriesBurned,
      );
      final totalMins = todayWorkouts.fold<int>(
        0,
        (total, w) => total + w.durationSeconds,
      );

      return {
        'workouts_completed': todayWorkouts.length,
        'calories_burned': totalCals,
        'duration_minutes': totalMins ~/ 60,
        'completed_exercises': todayWorkouts.isEmpty ? 0 : todayWorkouts.length * 3,
      };
    } catch (e) {
      _logger.error('Error fetching today\'s stats', e);
      return {
        'workouts_completed': 0,
        'calories_burned': 0,
        'duration_minutes': 0,
        'completed_exercises': 0,
      };
    }
  }

  // Get weekly activity data
  Future<List<int>> getWeeklyActivityData() async {
    _logger.info('Fetching weekly activity data');
    try {
      final weekData = List<int>.filled(7, 0);

      for (final workout in _thisWeekWorkouts) {
        final dayOfWeek = workout.startTime.weekday - 1;
        weekData[dayOfWeek]++;
      }

      return weekData;
    } catch (e) {
      _logger.error('Error fetching weekly activity data', e);
      return List<int>.filled(7, 0);
    }
  }

  // Clear all workout data
  Future<void> clearWorkoutData() async {
    _logger.info('Clearing all workout data');
    _workouts = [];
    _workoutHistory = [];
    _thisWeekWorkouts = [];
    _totalWorkouts = 0;
    _streak = 0;
    _totalCalories = 0;
    _avgDuration = 0;
    _lastDataSync = null;
    _activeWorkout = null;
    _cacheManager.clear('workout_stats');
    notifyListeners();
  }

  @override
  void dispose() {
    _logger.info('Disposing WorkoutProvider');
    super.dispose();
  }
}
