import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/logger/app_logger.dart';
import 'core/router/app_router.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/habit_repository.dart';
import 'data/repositories/task_repository.dart';
import 'data/repositories/admin_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/habits/bloc/habit_bloc.dart';
import 'features/tasks/bloc/task_bloc.dart';
import 'shared/services/notification_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR', null);
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  await NotificationService.instance.initialize();
  AppLogger.info('Uygulama başlatıldı', tag: 'MAIN');

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool(AppConstants.prefThemeMode) ?? false;

  runApp(ZinciriKirmaApp(isDark: isDark));
}

class ZinciriKirmaApp extends StatefulWidget {
  final bool isDark;
  const ZinciriKirmaApp({super.key, required this.isDark});

  static _ZinciriKirmaAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_ZinciriKirmaAppState>();

  @override
  State<ZinciriKirmaApp> createState() => _ZinciriKirmaAppState();
}

class _ZinciriKirmaAppState extends State<ZinciriKirmaApp> {
  late ThemeMode _themeMode;
  late AuthBloc _authBloc;
  late HabitBloc _habitBloc;
  late TaskBloc _taskBloc;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.isDark ? ThemeMode.dark : ThemeMode.light;
    _authBloc = AuthBloc(authRepository: AuthRepository())
      ..add(AuthCheckRequested());
    _habitBloc = HabitBloc(habitRepository: HabitRepository());
    _taskBloc = TaskBloc(taskRepository: TaskRepository());
  }

  @override
  void dispose() {
    _authBloc.close();
    _habitBloc.close();
    _taskBloc.close();
    super.dispose();
  }

  void toggleTheme() async {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      AppConstants.prefThemeMode,
      _themeMode == ThemeMode.dark,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider(create: (_) => HabitRepository()),
        RepositoryProvider(create: (_) => TaskRepository()),
        RepositoryProvider(create: (_) => AdminRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider.value(value: _habitBloc),
          BlocProvider.value(value: _taskBloc),
        ],
        child: Builder(
          builder: (context) {
            final router = AppRouter.createRouter(_authBloc);
            return MaterialApp.router(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: _themeMode,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
