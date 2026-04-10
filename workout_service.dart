import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_model.dart';
import '../models/workout_session_model.dart';
import '../utils/constants.dart';

class WorkoutService {
  static const String _workoutHistoryKey = 'workout_history';
  static const String _currentWorkoutKey = 'current_workout';
  static const String _savedWorkoutsKey = 'saved_workouts';

  // Get saved workout library
  static Future<List<WorkoutModel>> getSavedWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!prefs.containsKey(_savedWorkoutsKey)) {
        return AppConstants.sampleWorkouts
            .map((json) => WorkoutModel.fromJson(json))
            .toList();
      }

      final workoutsJson = prefs.getStringList(_savedWorkoutsKey) ?? [];
      return workoutsJson
          .map((json) => WorkoutModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return AppConstants.sampleWorkouts
          .map((json) => WorkoutModel.fromJson(json))
          .toList();
    }
  }

  // Persist workout library
  static Future<bool> saveWorkouts(List<WorkoutModel> workouts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workoutsJson = workouts
          .map((workout) => jsonEncode(workout.toJson()))
          .toList();
      return await prefs.setStringList(_savedWorkoutsKey, workoutsJson);
    } catch (e) {
      return false;
    }
  }

  // Get all workout history
  static Future<List<WorkoutSession>> getWorkoutHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_workoutHistoryKey) ?? [];

      return historyJson
          .map((json) => WorkoutSession.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Add workout to history
  static Future<bool> addWorkoutHistory(WorkoutSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_workoutHistoryKey) ?? [];
      historyJson.add(jsonEncode(session.toJson()));
      return await prefs.setStringList(_workoutHistoryKey, historyJson);
    } catch (e) {
      return false;
    }
  }

  // Get current workout session
  static Future<WorkoutSession?> getCurrentWorkout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_currentWorkoutKey);
      if (json != null) {
        return WorkoutSession.fromJson(jsonDecode(json));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Save current workout
  static Future<bool> saveCurrentWorkout(WorkoutSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(
        _currentWorkoutKey,
        jsonEncode(session.toJson()),
      );
    } catch (e) {
      return false;
    }
  }

  // Clear current workout
  static Future<bool> clearCurrentWorkout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_currentWorkoutKey);
    } catch (e) {
      return false;
    }
  }

  // Get total workouts completed
  static Future<int> getTotalWorkoutsCompleted() async {
    try {
      final history = await getWorkoutHistory();
      return history.where((w) => w.completed).length;
    } catch (e) {
      return 0;
    }
  }

  // Get total calories burned
  static Future<int> getTotalCaloriesBurned() async {
    try {
      final history = await getWorkoutHistory();
      return history.fold<int>(
        0,
        (total, session) => total + session.caloriesBurned,
      );
    } catch (e) {
      return 0;
    }
  }

  // Get this week's workouts
  static Future<List<WorkoutSession>> getThisWeekWorkouts() async {
    try {
      final history = await getWorkoutHistory();
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));

      return history
          .where((w) => w.startTime.isAfter(weekAgo) && w.completed)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get this month's workouts
  static Future<List<WorkoutSession>> getThisMonthWorkouts() async {
    try {
      final history = await getWorkoutHistory();
      final now = DateTime.now();
      final monthAgo = now.subtract(const Duration(days: 30));

      return history
          .where((w) => w.startTime.isAfter(monthAgo) && w.completed)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Calculate streak
  static Future<int> calculateStreak() async {
    try {
      final history = await getWorkoutHistory();
      if (history.isEmpty) return 0;

      // Sort by date descending
      final sortedHistory = history.where((w) => w.completed).toList();
      sortedHistory.sort((a, b) => b.startTime.compareTo(a.startTime));

      int streak = 0;
      DateTime? lastDate;

      for (final session in sortedHistory) {
        final sessionDate = DateTime(
          session.startTime.year,
          session.startTime.month,
          session.startTime.day,
        );
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        if (lastDate == null) {
          if (sessionDate == today ||
              sessionDate == today.subtract(const Duration(days: 1))) {
            streak = 1;
            lastDate = sessionDate;
          } else {
            break;
          }
        } else {
          final expectedDate = lastDate.subtract(const Duration(days: 1));
          if (sessionDate == expectedDate) {
            streak++;
            lastDate = sessionDate;
          } else {
            break;
          }
        }
      }

      return streak;
    } catch (e) {
      return 0;
    }
  }

  // Get today's workouts
  static Future<List<WorkoutSession>> getTodayWorkouts() async {
    try {
      final history = await getWorkoutHistory();
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      return history
          .where((w) =>
              w.startTime.isAfter(startOfDay) &&
              w.startTime.isBefore(endOfDay) &&
              w.completed)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get average workout duration (in minutes)
  static Future<double> getAverageWorkoutDuration() async {
    try {
      final history = await getWorkoutHistory();
      if (history.isEmpty) return 0;

      final completedWorkouts = history.where((w) => w.completed).toList();
      if (completedWorkouts.isEmpty) return 0;

      final totalSeconds =
          completedWorkouts.fold<int>(0, (total, w) => total + w.durationSeconds);
      return totalSeconds / completedWorkouts.length / 60;
    } catch (e) {
      return 0;
    }
  }
}
