import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import 'fake_task_repository.dart';

void main() {
  group('TaskFormScreen', () {
    testWidgets('valida título vacío y muestra error', (tester) async {
      final repository = FakeTaskRepository();
      final viewModel = TasksViewModel(repository);

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>(
          create: (_) => viewModel,
          child: const MaterialApp(home: TaskFormScreen()),
        ),
      );

      expect(find.text('Nueva tarea'), findsOneWidget);

      await tester.tap(find.text('Guardar'));
      await tester.pump();

      expect(find.text('El título es obligatorio'), findsOneWidget);
      expect(viewModel.tasks, isEmpty);
    });

    testWidgets('crea tarea con datos válidos', (tester) async {
      final repository = FakeTaskRepository();
      final viewModel = TasksViewModel(repository);

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>(
          create: (_) => viewModel,
          child: const MaterialApp(home: TaskFormScreen()),
        ),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Tarea válida');
      await tester.enterText(find.byType(TextFormField).at(1), 'Descripción');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(viewModel.tasks.length, 1);
      expect(viewModel.tasks[0].title, 'Tarea válida');
    });
  });

  group('TaskListScreen', () {
    testWidgets('muestra mensaje cuando lista está vacía', (tester) async {
      final repository = FakeTaskRepository();
      final viewModel = TasksViewModel(repository);

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>(
          create: (_) => viewModel,
          child: const MaterialApp(home: TaskListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Mis tareas'), findsOneWidget);
      expect(find.text('Todavía no hay tareas'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('muestra tareas cuando hay datos', (tester) async {
      final tasks = [
        Task(
          id: 1,
          title: 'Tarea 1',
          description: 'Desc 1',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        Task(
          id: 2,
          title: 'Tarea 2',
          description: 'Desc 2',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
      ];
      final repository = FakeTaskRepository(initialTasks: tasks);
      final viewModel = TasksViewModel(repository);

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>(
          create: (_) => viewModel,
          child: const MaterialApp(home: TaskListScreen()),
        ),
      );

      await viewModel.loadTasks();
      await tester.pumpAndSettle();

      expect(find.text('Tarea 1'), findsOneWidget);
      expect(find.text('Tarea 2'), findsOneWidget);
      expect(find.text('Prioridad: Alta'), findsOneWidget);
      expect(find.text('Prioridad: Media'), findsOneWidget);

      final tarea1Item = find.ancestor(
        of: find.text('Tarea 1'),
        matching: find.byType(ListTile),
      );
      final tarea2Item = find.ancestor(
        of: find.text('Tarea 2'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(
          of: tarea1Item,
          matching: find.byIcon(Icons.radio_button_unchecked),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: tarea2Item,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
    });

    testWidgets('muestra error cuando falla la carga', (tester) async {
      final repository = FakeTaskRepository();
      repository.setShouldThrow(true, 'Error de conexión');
      final viewModel = TasksViewModel(repository);

      await tester.pumpWidget(
        ChangeNotifierProvider<TasksViewModel>(
          create: (_) => viewModel,
          child: const MaterialApp(home: TaskListScreen()),
        ),
      );

      await tester.tap(find.byIcon(Icons.refresh).first);
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar las tareas.'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsNWidgets(2));
    });
  });
}
