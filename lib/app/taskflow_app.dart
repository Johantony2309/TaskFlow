import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_theme.dart';
import '../core/settings_screen.dart';
import '../core/user_preferences.dart';
import '../features/tasks/presentation/task_detail_screen.dart';
import '../features/tasks/presentation/task_form_screen.dart';
import '../features/tasks/presentation/task_list_screen.dart';
import '../features/tasks/presentation/tasks_view_model.dart';
import '../features/tasks/data/remote_task_repository.dart';
import '../features/tasks/data/task_api_service.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
    GoRoute(
      path: '/task/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        return TaskDetailScreen(taskId: id);
      },
    ),
    GoRoute(path: '/new', builder: (context, state) => const TaskFormScreen()),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => UserPreferences(SharedPreferencesAsync())),
        Provider(create: (_) => TaskApiService()),
        Provider(
          create: (context) =>
              RemoteTaskRepository(context.read<TaskApiService>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              TasksViewModel(context.read<RemoteTaskRepository>()),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'TaskFlow',
        theme: appTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
