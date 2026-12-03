import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  group('TasksViewModel', () {
    late FakeTaskRepository repository;
    late TasksViewModel viewModel;

    setUp(() {
      repository = FakeTaskRepository();
      viewModel = TasksViewModel(repository);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('lista vacía inicial', () async {
      expect(viewModel.tasks, isEmpty);
      expect(viewModel.isEmpty, isTrue);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
    });

    test('carga tareas y expone lista inmutable', () async {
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
      repository = FakeTaskRepository(initialTasks: tasks);
      viewModel = TasksViewModel(repository);

      await viewModel.loadTasks();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.tasks.length, 2);
      expect(viewModel.tasks[0].title, 'Tarea 1');
      expect(viewModel.tasks[1].title, 'Tarea 2');
      expect(() => viewModel.tasks.clear(), throwsUnsupportedError);
    });

    test('maneja error al cargar', () async {
      repository.setShouldThrow(true, 'Fallo de red');
      viewModel = TasksViewModel(repository);

      await viewModel.loadTasks();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, 'No se pudieron cargar las tareas.');
      expect(viewModel.tasks, isEmpty);
      expect(viewModel.isEmpty, isFalse);
    });

    test('toggleCompleted actualiza estado local y notifica', () async {
      final task = Task(
        id: 1,
        title: 'Tarea',
        description: 'Desc',
        priority: 'Alta',
        isCompleted: false,
        userId: 1,
      );
      repository = FakeTaskRepository(initialTasks: [task]);
      viewModel = TasksViewModel(repository);
      await viewModel.loadTasks();

      int notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.toggleCompleted(1);

      final updated = viewModel.findTask(1)!;
      expect(updated.isCompleted, isTrue);
      expect(notifications, 1);
      expect(viewModel.findTask(1)!.isCompleted, isTrue);
    });

    test('createTask agrega tarea y notifica', () async {
      int notifications = 0;
      viewModel.addListener(() => notifications++);

      final success = await viewModel.createTask(
        Task(
          id: 0,
          title: 'Nueva',
          description: 'Desc',
          priority: 'Baja',
          isCompleted: false,
          userId: 1,
        ),
      );

      expect(success, isTrue);
      expect(viewModel.tasks.length, 1);
      expect(viewModel.tasks[0].title, 'Nueva');
      expect(viewModel.tasks[0].id, 1);
      expect(notifications, 2);
    });

    test('updateTask modifica tarea existente', () async {
      final task = Task(
        id: 1,
        title: 'Original',
        description: 'Desc',
        priority: 'Alta',
        isCompleted: false,
        userId: 1,
      );
      repository = FakeTaskRepository(initialTasks: [task]);
      viewModel = TasksViewModel(repository);
      await viewModel.loadTasks();

      final updated = task.copyWith(title: 'Actualizada');
      final success = await viewModel.updateTask(updated);

      expect(success, isTrue);
      expect(viewModel.findTask(1)!.title, 'Actualizada');
    });

    test('deleteTask elimina tarea y notifica', () async {
      final task = Task(
        id: 1,
        title: 'Para borrar',
        description: 'Desc',
        priority: 'Alta',
        isCompleted: false,
        userId: 1,
      );
      repository = FakeTaskRepository(initialTasks: [task]);
      viewModel = TasksViewModel(repository);
      await viewModel.loadTasks();

      int notifications = 0;
      viewModel.addListener(() => notifications++);

      final success = await viewModel.deleteTask(1);

      expect(success, isTrue);
      expect(viewModel.tasks, isEmpty);
      expect(notifications, 2);
    });
  });
}
