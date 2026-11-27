import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/data/local_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  setUp(() => appRouter.go('/'));

  testWidgets('el botón Nueva tarea abre el formulario', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(LocalTaskRepository())..loadTasks(),
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();

    expect(find.text('No se encontró esta tarea.'), findsNothing);
    expect(find.text('Título'), findsOneWidget);
  });

  testWidgets('valida el título y la descripción del formulario', (
    tester,
  ) async {
    await _pumpLocalApp(tester);
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Agrega un título para identificar la tarea.'),
      findsOneWidget,
    );
    expect(
      find.text('Agrega una descripción para explicar el pendiente.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextFormField).first, 'AB');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Revisar las tareas',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(
      find.text('El título necesita al menos 3 caracteres.'),
      findsOneWidget,
    );
    expect(
      find.text('Agrega una descripción para explicar el pendiente.'),
      findsNothing,
    );

    await tester.enterText(find.byType(TextFormField).first, 'Revisar tareas');
    await tester.enterText(find.byType(TextFormField).at(1), 'abc');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(
      find.text('La descripción necesita al menos 5 caracteres.'),
      findsOneWidget,
    );
  });

  testWidgets('la fecha es opcional y el formulario devuelve el borrador', (
    tester,
  ) async {
    await _pumpLocalApp(tester);
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Preparar entrega',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Revisar el codelab completo.',
    );
    await tester.tap(find.text('Elegir fecha límite (opcional)'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar').last);
    await tester.pumpAndSettle();
    expect(find.text('Sin fecha límite seleccionada.'), findsOneWidget);

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Selecciona una prioridad para continuar.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('task-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alta').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Tarea creada'), findsOneWidget);
  });

  testWidgets('Cancelar vuelve a la lista sin mensaje', (tester) async {
    await _pumpLocalApp(tester);
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('muestra la lista y el detalle de una tarea', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(LocalTaskRepository())..loadTasks(),
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Especificar requisitos de TaskFlow'), findsOneWidget);

    await tester.tap(find.text('Especificar requisitos de TaskFlow'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle de tarea'), findsOneWidget);
    expect(
      find.text(
        'Definir usuario objetivo, historias, criterios y endpoints en el README.',
      ),
      findsOneWidget,
    );
    expect(find.text('Prioridad: Alta'), findsOneWidget);
    expect(find.text('Estado: pendiente'), findsOneWidget);

    await tester.tap(find.text('Marcar como completada'));
    await tester.pumpAndSettle();
    expect(find.text('Estado: completada'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Mis tareas'), findsOneWidget);
  });

  testWidgets('muestra carga y luego la lista recibida', (tester) async {
    final response = Completer<List<Task>>();
    await _pumpApp(tester, [() => response.future]);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete([_task]);
    await tester.pumpAndSettle();

    expect(find.text(_task.title), findsOneWidget);
  });

  testWidgets('permite actualizar la lista cuando no hay tareas', (
    tester,
  ) async {
    await _pumpApp(tester, [
      () async => <Task>[],
      () async => [_task],
    ]);
    await tester.pumpAndSettle();

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);

    await tester.tap(find.text('Actualizar'));
    await tester.pumpAndSettle();

    expect(find.text(_task.title), findsOneWidget);
  });

  testWidgets('reintentar recupera la lista después de un error', (
    tester,
  ) async {
    await _pumpApp(tester, [
      () => Future<List<Task>>.error(StateError('sin conexión')),
      () async => [_task],
    ]);
    await tester.pumpAndSettle();

    expect(find.text('No se pudieron cargar las tareas.'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text(_task.title), findsOneWidget);
    expect(find.text('No se pudieron cargar las tareas.'), findsNothing);
  });
}

const _task = Task(
  id: 1,
  title: 'Preparar entrega',
  description: 'Revisar los requisitos del proyecto.',
  priority: 'Media',
  isCompleted: false,
  userId: 2,
);

Future<void> _pumpApp(
  WidgetTester tester,
  List<Future<List<Task>> Function()> responses,
) {
  return tester.pumpWidget(
    ChangeNotifierProvider<TasksViewModel>(
      create: (_) =>
          TasksViewModel(_SequenceTaskRepository(responses))..loadTasks(),
      child: const TaskFlowApp(),
    ),
  );
}

Future<void> _pumpLocalApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TasksViewModel>(
      create: (_) => TasksViewModel(LocalTaskRepository())..loadTasks(),
      child: const TaskFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _SequenceTaskRepository implements TaskRepository {
  _SequenceTaskRepository(this._responses);

  final List<Future<List<Task>> Function()> _responses;

  @override
  Future<List<Task>> getTasks() => _responses.removeAt(0)();

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    throw UnimplementedError('Create is not used by this test repository.');
  }

  @override
  Future<void> updateTask(Task task) async {
    throw UnimplementedError('Update is not used by this test repository.');
  }

  @override
  Future<void> deleteTask(int id) async {
    throw UnimplementedError('Delete is not used by this test repository.');
  }

  @override
  void save(Task task) {}
}
