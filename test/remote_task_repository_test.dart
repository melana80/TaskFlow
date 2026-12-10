import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/tasks/data/remote_task_repository.dart';
import 'package:task_flow/features/tasks/data/task_api_service.dart';

void main() {
  test('consulta y envía cambios a los endpoints de JSONPlaceholder', () async {
    final requests = <RequestOptions>[];
    final dio =
        Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'))
          ..interceptors.add(
            InterceptorsWrapper(
              onRequest: (options, handler) {
                requests.add(options);
                switch (options.method) {
                  case 'GET':
                    handler.resolve(
                      Response(
                        requestOptions: options,
                        statusCode: 200,
                        data: [
                          {
                            'id': 1,
                            'title': 'delectus aut autem',
                            'completed': false,
                            'userId': 1,
                          },
                        ],
                      ),
                    );
                  case 'POST':
                    final payload = Map<String, dynamic>.from(
                      options.data as Map,
                    );
                    handler.resolve(
                      Response(
                        requestOptions: options,
                        statusCode: 201,
                        data: {
                          'id': 201,
                          'title': payload['title'],
                          'completed': false,
                          'userId': 1,
                        },
                      ),
                    );
                  default:
                    handler.resolve(
                      Response(
                        requestOptions: options,
                        statusCode: 200,
                        data: <String, dynamic>{},
                      ),
                    );
                }
              },
            ),
          );
    final repository = RemoteTaskRepository(TaskApiService(dio: dio));

    final loaded = await repository.getTasks();
    expect(loaded.single.title, 'Terminar el avance de TaskFlow');
    expect(requests[0].queryParameters['userId'], 1);

    final created = await repository.createTask(
      'Nueva tarea',
      'Descripción',
      'Alta',
    );
    expect(created.id, 201);
    final nextCreated = await repository.createTask(
      'Otra tarea',
      'Otra descripción',
      'Media',
    );
    expect(nextCreated.id, 202);
    await repository.updateTask(created.copyWith(title: 'Tarea actualizada'));
    await repository.deleteTask(created.id);

    expect(requests.map((request) => '${request.method} ${request.path}'), [
      'GET /todos',
      'POST /todos',
      'POST /todos',
      'PATCH /todos/201',
      'DELETE /todos/201',
    ]);
    expect(requests[1].data, {
      'title': 'Nueva tarea',
      'completed': false,
      'userId': 1,
    });
    expect(requests[3].data, {
      'title': 'Tarea actualizada',
      'completed': false,
    });
  });
}
