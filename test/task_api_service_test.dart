import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';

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
