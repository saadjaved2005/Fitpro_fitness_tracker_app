import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'services/storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/app_provider.dart';
import 'providers/achievement_provider.dart';
import 'providers/notification_provider.dart';
import 'utils/network_connectivity.dart';
import 'utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await StorageService.init();
    final logger = Logger();
    logger.info('🚀 Fitpro App Starting...');
    runApp(const FitproApp());
  } catch (e) {
    debugPrint('Error initializing app: $e');
    runApp(const ErrorApp());
  }
}

class FitproApp extends StatefulWidget {
  const FitproApp({Key? key}) : super(key: key);

  @override
  State<FitproApp> createState() => _FitproAppState();
}

class _FitproAppState extends State<FitproApp> {
  late NetworkConnectivity _networkConnectivity;
  final Logger _logger = Logger();

  @override
  void initState() {
    super.initState();
    _networkConnectivity = NetworkConnectivity();
    _networkConnectivity.startMonitoring();
    _logger.info('NetworkConnectivity monitoring started');
  }

  @override
  void dispose() {
    _networkConnectivity.stopMonitoring();
    _logger.info('App disposed');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => AppProvider()..initialize(),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider()..checkAuthStatus(),
        ),
        ChangeNotifierProvider(
          create: (context) => WorkoutProvider()..initialize(),
        ),
        ChangeNotifierProvider(
          create: (context) => AchievementProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => NotificationProvider(),
        ),
        StreamProvider<bool>(
          create: (context) => _networkConnectivity.onConnectivityChanged,
          initialData: true,
          catchError: (context, error) => true,
        ),
      ],
      child: Consumer<AppProvider>(
        builder: (context, appProvider, _) {
          return MaterialApp(
            title: 'Fitpro - Fitness Tracker',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appProvider.flutterThemeMode,
            debugShowCheckedModeBanner: false,
            initialRoute: Routes.splash,
            routes: Routes.getRoutes(),
            onGenerateRoute: Routes.onGenerateRoute,
            builder: (context, widget) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaleFactor: 1.0,
                ),
                child: widget ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}

// Error fallback app
class ErrorApp extends StatelessWidget {
  const ErrorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.error, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text('Error initializing app'),
              SizedBox(height: 8),
              Text('Please restart the app'),
            ],
          ),
        ),
      ),
    );
  }
}
