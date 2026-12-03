import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  final List<Task> _tasks = [];
  bool _shouldThrow = false;
  String _errorMessage = 'Error simulado';

  FakeTaskRepository({List<Task>? initialTasks}) {
    if (initialTasks != null) {
      _tasks.addAll(initialTasks);
    }
  }

  void setShouldThrow(bool shouldThrow, [String? message]) {
    _shouldThrow = shouldThrow;
    if (message != null) _errorMessage = message;
  }

  @override
  Future<List<Task>> getTasks() async {
    if (_shouldThrow) throw Exception(_errorMessage);
    return List.unmodifiable(_tasks);
  }

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
    } else {
      _tasks.add(task);
    }
  }

  @override
  Future<Task> createTask(Task task) async {
    if (_shouldThrow) throw Exception(_errorMessage);
    final newId = _tasks.isEmpty
        ? 1
        : _tasks.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
    final newTask = Task(
      id: newId,
      title: task.title,
      description: task.description,
      priority: task.priority,
      isCompleted: task.isCompleted,
      userId: task.userId,
    );
    _tasks.add(newTask);
    return newTask;
  }

  @override
  Future<Task> updateTask(Task task) async {
    if (_shouldThrow) throw Exception(_errorMessage);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
      return task;
    }
    throw Exception('Tarea no encontrada');
  }

  @override
  Future<void> deleteTask(int id) async {
    if (_shouldThrow) throw Exception(_errorMessage);
    _tasks.removeWhere((t) => t.id == id);
  }
}
