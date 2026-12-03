import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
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
