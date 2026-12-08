import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

class MockTasksViewModel extends Mock implements TasksViewModel {}

void main() {
  late MockTasksViewModel mockViewModel;

  setUp(() {
    mockViewModel = MockTasksViewModel();
    when(() => mockViewModel.tasks).thenReturn([]);
    when(() => mockViewModel.isLoading).thenReturn(false);
    when(() => mockViewModel.isEmpty).thenReturn(true);
    when(() => mockViewModel.errorMessage).thenReturn(null);
    when(() => mockViewModel.isSaving).thenReturn(false);
    when(() => mockViewModel.loadTasks()).thenAnswer((_) async {});
  });

  Widget createWidgetUnderTest() {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const TaskListScreen()),
        GoRoute(
          path: '/task/:id',
          builder: (context, state) => const Scaffold(),
        ),
        GoRoute(path: '/new', builder: (context, state) => const Scaffold()),
        GoRoute(
          path: '/settings',
          builder: (context, state) =>
              Scaffold(appBar: AppBar(title: const Text('Configuraci\u00F3n'))),
        ),
      ],
    );

    return ChangeNotifierProvider<TasksViewModel>.value(
      value: mockViewModel,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('shows settings button in AppBar', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.refresh),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping settings button navigates to /settings', (tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('Configuraci\u00F3n'), findsOneWidget);
  });
}
