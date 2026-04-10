import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/workout_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/reusable_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutProvider>().loadWorkoutData();
    });
  }

  void _onNavItemTapped(int index) {
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.of(context).pushReplacementNamed(Routes.workouts);
        break;
      case 2:
        Navigator.of(context).pushReplacementNamed(Routes.progress);
        break;
      case 3:
        Navigator.of(context).pushReplacementNamed(Routes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.achievements),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () =>
                Navigator.of(context).pushNamed(Routes.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WelcomeSection(),
              const SizedBox(height: AppSpacing.xxl),
              const _CalorieGoalCard(),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed(Routes.workouts),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Workout'),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(
                title: 'Quick Stats',
                subtitle: 'This week',
              ),
              const SizedBox(height: AppSpacing.lg),
              Consumer<WorkoutProvider>(
                builder: (context, workoutProvider, _) {
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.lg,
                    crossAxisSpacing: AppSpacing.lg,
                    children: [
                      StatCard(
                        title: 'Completed',
                        value: workoutProvider.totalWorkouts.toString(),
                        icon: Icons.fitness_center,
                      ),
                      StatCard(
                        title: 'Streak',
                        value: '${workoutProvider.streak} days',
                        icon: Icons.local_fire_department,
                        iconColor: Colors.orange,
                      ),
                      StatCard(
                        title: 'Plans',
                        value: workoutProvider.availableWorkoutCount.toString(),
                        icon: Icons.library_books_outlined,
                        iconColor: Colors.purple,
                      ),
                      StatCard(
                        title: 'Avg Duration',
                        value: '${workoutProvider.avgDuration.toStringAsFixed(0)}m',
                        icon: Icons.schedule,
                        iconColor: Colors.blue,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
              Consumer<WorkoutProvider>(
                builder: (context, workoutProvider, _) {
                  final workouts = workoutProvider.workouts.take(3).toList();
                  final recentSession = workoutProvider.recentWorkoutHistory.isEmpty
                      ? null
                      : workoutProvider.recentWorkoutHistory.first;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Workout Library',
                        subtitle: 'Shared with your workout tab',
                        onViewAll: () =>
                            Navigator.of(context).pushNamed(Routes.workouts),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (workouts.isEmpty)
                        const EmptyStateWidget(
                          icon: Icons.playlist_add,
                          title: 'No Workout Plans',
                          message: 'Create a workout from the workout tab and it will show up here.',
                        )
                      else
                        Column(
                          children: workouts
                              .map(
                                (workout) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.lg,
                                  ),
                                  child: CustomCard(
                                    child: ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(workout.name),
                                      subtitle: Text(
                                        '${workout.duration} min | ${workout.exercises.length} exercises',
                                      ),
                                      trailing:
                                          const Icon(Icons.arrow_forward_ios, size: 16),
                                      onTap: () {
                                        context
                                            .read<WorkoutProvider>()
                                            .selectWorkout(workout);
                                        Navigator.of(context).pushNamed(
                                          Routes.exerciseDetails,
                                          arguments: workout.id,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(
                        title: 'Recent Activity',
                        subtitle: 'Synced from your progress history',
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (recentSession == null)
                        const EmptyStateWidget(
                          icon: Icons.history,
                          title: 'No Activity Yet',
                          message: 'Finish a workout and your latest session will appear here.',
                        )
                      else
                        CustomCard(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.check_circle, color: Colors.green),
                            title: Text(recentSession.workoutName),
                            subtitle: Text(
                              '${recentSession.durationSeconds ~/ 60} min | ${recentSession.caloriesBurned} cal',
                            ),
                            trailing: Text(
                              '${recentSession.startTime.day}/${recentSession.startTime.month}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back! 👋',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Let\'s crush your fitness goals today',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _CalorieGoalCard extends StatelessWidget {
  const _CalorieGoalCard();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: context.read<WorkoutProvider>().getTodayStats(),
      builder: (context, snapshot) {
        final todayCalories = snapshot.data?['calories_burned'] as int? ?? 0;
        final completedWorkouts =
            snapshot.data?['workouts_completed'] as int? ?? 0;
        final targetCalories = AppConstants.calorieTarget;
        final progress = targetCalories == 0
            ? 0.0
            : (todayCalories / targetCalories).clamp(0.0, 1.0);

        return GradientCard(
          gradient: Brightness.light == Theme.of(context).brightness
              ? AppColors.primaryGradientLight
              : AppColors.primaryGradientDark,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Goal",
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  Icon(
                    Icons.local_fire_department,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$targetCalories Calories',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$completedWorkouts workout${completedWorkouts == 1 ? '' : 's'} completed today',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '$todayCalories / $targetCalories',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
