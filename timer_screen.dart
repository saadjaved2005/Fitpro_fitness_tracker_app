import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../config/theme.dart';
import '../../providers/workout_provider.dart';
import '../../widgets/reusable_widgets.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({Key? key}) : super(key: key);

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Timer? _timer;
  int _remainingSeconds = 60;
  int _totalSeconds = 0;
  bool _isRunning = false;
  bool _isResting = false;
  int _completedSets = 0;
  int _caloriesBurned = 0;

  @override
  void initState() {
    super.initState();
    _totalSeconds = _remainingSeconds;
  }

  void _startTimer() {
    if (_isRunning) return;

    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          if (!_isResting) {
            _caloriesBurned += 2;
          }
        } else {
          _timer?.cancel();
          _isRunning = false;
          if (!_isResting) {
            _completedSets++;
            _showSetCompleteDialog();
          }
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = 60;
      _isRunning = false;
    });
  }

  void _toggleRest() {
    _pauseTimer();
    setState(() {
      _isResting = !_isResting;
      _remainingSeconds = _isResting ? 30 : 60;
      _totalSeconds = _remainingSeconds;
    });
  }

  void _showSetCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Complete! 💪'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Set $_completedSets completed'),
            const SizedBox(height: AppSpacing.md),
            Text('Calories burned: $_caloriesBurned'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
              _toggleRest();
            },
            child: const Text('Rest'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
            },
            child: const Text('Skip Rest'),
          ),
        ],
      ),
    );
  }

  void _completeWorkout() {
    final workoutProvider = context.read<WorkoutProvider>();
    final activeWorkout = workoutProvider.activeWorkout;
    final calculatedDuration = _totalSeconds * _completedSets;
    final fallbackDurationSeconds = (activeWorkout?.duration ?? 1) * 60;

    workoutProvider.completeWorkout(
      workoutId: activeWorkout?.id ?? '',
      workoutName: activeWorkout?.name ?? 'Current Workout',
      durationSeconds: math.max(calculatedDuration, fallbackDurationSeconds),
      caloriesBurned: _caloriesBurned,
    ).then((success) {
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workout saved!')),
        );
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeWorkout = context.watch<WorkoutProvider>().activeWorkout;
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeDisplay =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final progressValue = 1 - (_remainingSeconds / _totalSeconds);

    return Scaffold(
      appBar: AppBar(
        title: Text(activeWorkout?.name ?? 'Workout Timer'),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status Badge
              BadgeWidget(
                label: _isResting ? 'Rest Time' : 'Exercise Time',
                icon: _isResting
                    ? Icons.favorite_border
                    : Icons.local_fire_department,
              ),
              const SizedBox(height: AppSpacing.huge),

              // Timer Display with Progress Ring
              SizedBox(
                width: 300,
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: Brightness.light == Theme.of(context).brightness
                            ? AppColors.primaryGradientLight
                            : AppColors.primaryGradientDark,
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.3),
                            blurRadius: AppElevations.xl,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      height: 280,
                      child: CircularProgressIndicator(
                        value: progressValue,
                        strokeWidth: 12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                        backgroundColor: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          timeDisplay,
                          style:
                              Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          activeWorkout == null
                              ? 'Set ${_completedSets + 1}'
                              : '${activeWorkout.exercises.length} exercises planned',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.huge),

              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        _completedSets.toString(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        'Sets',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        _caloriesBurned.toString(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        'Calories',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.huge),

              // Control Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow,
                    ),
                    label: Text(
                      _isRunning ? 'Pause' : 'Start',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  OutlinedButton.icon(
                    onPressed: _resetTimer,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Rest Toggle
              OutlinedButton(
                onPressed: _toggleRest,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                child: Text(
                  _isResting ? 'Back to Exercise' : 'Start Rest',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Complete Workout
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _completeWorkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Complete Workout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
