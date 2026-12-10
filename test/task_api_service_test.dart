import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/remote_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('getTasks consulta /todos y filtra por userId', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    final service = TaskApiService(dio: dio);

    final tasks = await service.getTasks();

    expect(adapter.requestedPath, '/todos');
    expect(adapter.requestedUserId, '2');
    expect(tasks.single.id, 1);
    dio.close();
  });

  test(
    'create, update y delete usan los endpoints y datos esperados',
    () async {
      final adapter = _CrudAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final service = TaskApiService(dio: dio);

      final created = await service.createTask('Preparar entrega');
      await service.updateTask(
        Task(
          id: created.id,
          title: 'Preparar entrega editada',
          description: '',
          priority: 'Alta',
          isCompleted: true,
          userId: 2,
        ),
      );
      await service.deleteTask(created.id);

      expect(adapter.calls.map((call) => '${call.method} ${call.path}'), [
        'POST /todos',
        'PATCH /todos/10',
        'DELETE /todos/10',
      ]);
      expect(adapter.calls[0].data, {
        'title': 'Preparar entrega',
        'completed': false,
        'userId': 2,
      });
      expect(adapter.calls[1].data, {
        'title': 'Preparar entrega editada',
        'completed': true,
      });
      dio.close();
    },
  );

  test('traduce una respuesta HTTP de error', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = _StatusAdapter(404);
    final repository = RemoteTaskRepository(TaskApiService(dio: dio));

    await expectLater(
      repository.getTasks(),
      throwsA(
        isA<TaskFailure>().having(
          (failure) => failure.message,
          'message',
          contains('HTTP 404'),
        ),
      ),
    );
    dio.close();
  });

  test('traduce un error de conexion', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = _ConnectionErrorAdapter();
    final repository = RemoteTaskRepository(TaskApiService(dio: dio));

    await expectLater(
      repository.getTasks(),
      throwsA(
        isA<TaskFailure>().having(
          (failure) => failure.message,
          'message',
          'Revisa tu conexión a internet.',
        ),
      ),
    );
    dio.close();
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  String? requestedPath;
  String? requestedUserId;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedPath = options.uri.path;
    requestedUserId = options.queryParameters['userId']?.toString();
    return ResponseBody.fromString(
      jsonEncode([
        {'id': 1, 'title': 'Preparar demo', 'completed': false, 'userId': 2},
      ]),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _RecordedCall {
  const _RecordedCall(this.method, this.path, this.data);

  final String method;
  final String path;
  final Object? data;
}

class _CrudAdapter implements HttpClientAdapter {
  final calls = <_RecordedCall>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(_RecordedCall(options.method, options.uri.path, options.data));
    if (options.method == 'POST') {
      return ResponseBody.fromString(
        jsonEncode({
          'id': 10,
          'title': 'Preparar entrega',
          'completed': false,
          'userId': 2,
        }),
        201,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('', 200);
  }

  @override
  void close({bool force = false}) {}
}

class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter(this.statusCode);

  final int statusCode;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString('', statusCode);

  @override
  void close({bool force = false}) {}
}

class _ConnectionErrorAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
    );
  }

  @override
  void close({bool force = false}) {}
}
