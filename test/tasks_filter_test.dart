import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  late FakeTaskRepository repository;
  late TasksViewModel viewModel;

  setUp(() async {
    repository = FakeTaskRepository(
      initialTasks: [
        Task(
          id: 1,
          title: 'Estudiar Flutter',
          description: 'Practicar widgets',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        Task(
          id: 2,
          title: 'Comprar materiales',
          description: 'Comprar cuadernos',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
        Task(
          id: 3,
          title: 'Repasar FLUTTER',
          description: 'Preparar examen',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
      ],
    );

    viewModel = TasksViewModel(repository);
    await viewModel.loadTasks();
  });

  tearDown(() {
    viewModel.dispose();
  });

  test('busca por titulo sin distinguir mayusculas', () {
    viewModel.setQuery('flutter');

    expect(viewModel.visibleTasks.length, 2);
    expect(viewModel.visibleTasks.map((task) => task.id).toList(), [1, 3]);
  });

  test('muestra solo tareas pendientes', () {
    viewModel.setOnlyPending(true);

    expect(viewModel.visibleTasks.map((task) => task.id).toList(), [1, 3]);
  });

  test('combina busqueda y filtro de pendientes', () {
    viewModel.setQuery('comprar');
    viewModel.setOnlyPending(true);

    expect(viewModel.visibleTasks, isEmpty);
  });

  test('muestra cero coincidencias sin eliminar tareas', () {
    viewModel.setQuery('inexistente');

    expect(viewModel.visibleTasks, isEmpty);
    expect(viewModel.tasks.length, 3);
  });

  test('limpiar filtros restaura todas las tareas', () {
    viewModel.setQuery('flutter');
    viewModel.setOnlyPending(true);

    viewModel.clearFilters();

    expect(viewModel.query, isEmpty);
    expect(viewModel.onlyPending, isFalse);
    expect(viewModel.visibleTasks.length, 3);
  });

  test('los filtros no modifican el repositorio', () async {
    viewModel.setQuery('flutter');
    viewModel.setOnlyPending(true);

    final originalTasks = await repository.getTasks();

    expect(originalTasks.length, 3);
    expect(viewModel.tasks.length, 3);
    expect(originalTasks[1].title, 'Comprar materiales');
  });
}
