import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test(
    'visibleTasks combines trimmed case-insensitive query and pending state',
    () async {
      final repository = _CountingTaskRepository([
        _task(1, 'Plan semanal', isCompleted: false),
        _task(2, 'Plan de viaje', isCompleted: true),
        _task(3, 'Comprar café', isCompleted: false),
      ]);
      final model = TasksViewModel(repository);
      await model.loadTasks();

      model.setQuery('  pLaN ');
      expect(model.visibleTasks.map((task) => task.id), [1, 2]);

      model.setOnlyPending(true);
      expect(model.visibleTasks.map((task) => task.id), [1]);
      expect(model.tasks, hasLength(3));
      expect(repository.getTasksCalls, 1);
    },
  );

  test(
    'clearFilters clears query and pending state and notifies listeners',
    () async {
      final repository = _CountingTaskRepository([
        _task(1, 'Plan semanal', isCompleted: false),
        _task(2, 'Plan de viaje', isCompleted: true),
      ]);
      final model = TasksViewModel(repository);
      await model.loadTasks();
      var notifications = 0;
      model.addListener(() => notifications++);

      model.setQuery('plan');
      model.setOnlyPending(true);
      model.clearFilters();

      expect(model.query, '');
      expect(model.onlyPending, isFalse);
      expect(model.visibleTasks, hasLength(2));
      expect(notifications, 3);
      expect(repository.getTasksCalls, 1);
    },
  );

  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('crear tarea conserva título, descripción y prioridad', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.createTask('Preparar demo', 'Revisar requisitos', 'Alta');

    expect(model.tasks.single.title, 'Preparar demo');
    expect(model.tasks.single.description, 'Revisar requisitos');
    expect(model.tasks.single.priority, 'Alta');
  });
}

Task _task(int id, String title, {required bool isCompleted}) {
  return Task(
    id: id,
    title: title,
    description: '',
    priority: 'Normal',
    isCompleted: isCompleted,
    userId: 1,
  );
}

class _CountingTaskRepository extends FakeTaskRepository {
  _CountingTaskRepository(super.items);

  int getTasksCalls = 0;

  @override
  Future<List<Task>> getTasks() {
    getTasksCalls++;
    return super.getTasks();
  }
}
