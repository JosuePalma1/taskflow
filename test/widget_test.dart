import 'dart:async';

import 'package:flutter/foundation.dart';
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
    expect(find.text('Preparar entrega'), findsOneWidget);
  });

  testWidgets('Cancelar vuelve a la lista sin mensaje', (tester) async {
    final repository = LocalTaskRepository();
    await _pumpRepositoryApp(tester, repository);
    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(await repository.getTasks(), hasLength(5));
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

  testWidgets('editar actualiza y eliminar confirma en la lista', (
    tester,
  ) async {
    await _pumpLocalApp(tester);
    await tester.tap(find.text('Especificar requisitos de TaskFlow'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    final titleField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(titleField, 'Preparar entrega semanal');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Preparar entrega semanal'), findsOneWidget);
    expect(find.text('Tarea actualizada'), findsOneWidget);

    await tester.tap(find.byTooltip('Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Mis tareas'), findsOneWidget);
    expect(find.text('Preparar entrega semanal'), findsNothing);
    expect(find.text('Tarea eliminada'), findsOneWidget);
  });

  testWidgets('muestra el error cuando fallan las escrituras', (tester) async {
    await _pumpRepositoryApp(tester, _FailingTaskRepository());

    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Nueva tarea');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Descripcion valida',
    );
    await tester.tap(find.byKey(const ValueKey('task-priority')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alta').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo crear la tarea'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Especificar requisitos de TaskFlow'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    final titleField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(titleField, 'Titulo editado');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo actualizar la tarea.'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudo eliminar la tarea.'), findsOneWidget);
  });

  testWidgets('muestra cero coincidencias y permite limpiar filtros', (
    tester,
  ) async {
    await _pumpApp(tester, [
      () async => [_task, _completedTask],
    ]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Solo pendientes'));
    await tester.pumpAndSettle();
    expect(find.text(_task.title), findsOneWidget);
    expect(find.text(_completedTask.title), findsNothing);
    await tester.tap(find.text('Solo pendientes'));
    await tester.pumpAndSettle();
    expect(find.text(_completedTask.title), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sin coincidencias');
    await tester.pumpAndSettle();

    expect(find.text('No hay resultados para estos filtros.'), findsOneWidget);
    expect(find.text(_task.title), findsNothing);

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();

    expect(find.text(_task.title), findsOneWidget);
    expect(find.text('No hay resultados para estos filtros.'), findsNothing);
  });

  testWidgets(
    'mantiene textos y acciones visibles con texto grande en Android',
    (tester) async {
      final originalPlatform = debugDefaultTargetPlatformOverride;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      try {
        await _pumpApp(tester, [
          () async => [_task],
          () async => <Task>[],
          () => Future<List<Task>>.error(StateError('sin conexión')),
          () async => [_task],
        ]);
        await tester.pumpAndSettle();

        _expectVisible(tester, find.text('Mis tareas'));
        _expectVisible(tester, find.text(_task.title));
        _expectVisible(tester, find.text('Nueva tarea'));
        _expectVisible(tester, find.byTooltip('Actualizar tareas'));
        _expectVisible(tester, find.byTooltip('Configuración'));

        await tester.tap(find.text(_task.title));
        await tester.pumpAndSettle();
        _expectVisible(tester, find.text('Detalle de tarea'));
        _expectVisible(tester, find.text(_task.title));
        _expectVisible(tester, find.byTooltip('Editar título'));
        _expectVisible(tester, find.byTooltip('Eliminar tarea'));
        await tester.pageBack();
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'sin coincidencias');
        await tester.pumpAndSettle();
        _expectVisible(
          tester,
          find.text('No hay resultados para estos filtros.'),
        );
        _expectVisible(tester, find.text('Limpiar filtros'));

        await tester.tap(find.text('Limpiar filtros'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Actualizar tareas'));
        await tester.pumpAndSettle();
        _expectVisible(
          tester,
          find.text('Todavía no hay tareas para mostrar.'),
        );
        _expectVisible(tester, find.text('Actualizar'));

        await tester.tap(find.text('Actualizar'));
        await tester.pumpAndSettle();
        _expectVisible(tester, find.text('No se pudieron cargar las tareas.'));
        _expectVisible(tester, find.text('Reintentar'));

        await tester.tap(find.text('Reintentar'));
        await tester.pumpAndSettle();
        _expectVisible(tester, find.text(_task.title));
        expect(tester.takeException(), isNull);
      } finally {
        debugDefaultTargetPlatformOverride = originalPlatform;
      }
    },
  );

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

const _completedTask = Task(
  id: 2,
  title: 'Entregar informe',
  description: 'Revisar el informe final.',
  priority: 'Baja',
  isCompleted: true,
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

Future<void> _pumpRepositoryApp(
  WidgetTester tester,
  TaskRepository repository,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<TasksViewModel>(
      create: (_) => TasksViewModel(repository)..loadTasks(),
      child: const TaskFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectVisible(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  final rect = tester.getRect(finder);
  final screenSize = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(rect.left, greaterThanOrEqualTo(0));
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.right, lessThanOrEqualTo(screenSize.width));
  expect(rect.bottom, lessThanOrEqualTo(screenSize.height));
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

class _FailingTaskRepository implements TaskRepository {
  final LocalTaskRepository _delegate = LocalTaskRepository();

  @override
  Future<List<Task>> getTasks() => _delegate.getTasks();

  @override
  Future<Task> createTask(String title, String description, String priority) =>
      Future<Task>.error(StateError('create failed'));

  @override
  Future<void> updateTask(Task task) =>
      Future<void>.error(StateError('update failed'));

  @override
  Future<void> deleteTask(int id) =>
      Future<void>.error(StateError('delete failed'));

  @override
  void save(Task task) => _delegate.save(task);
}
