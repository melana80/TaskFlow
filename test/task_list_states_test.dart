import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:task_flow/app/taskflow_app.dart';
import 'package:task_flow/core/task_failure.dart';
import 'package:task_flow/features/tasks/data/task_api_task_mapper.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_detail_screen.dart';
import 'package:task_flow/features/tasks/presentation/tasks_view_model.dart';

typedef TaskLoader = Future<List<Task>> Function();
typedef TaskCreator = Future<Task> Function(
  String title,
  String description,
  String priority,
);
typedef TaskUpdater = Future<void> Function(Task task);
typedef TaskDeleter = Future<void> Function(int id);

class ScriptedTaskRepository implements TaskRepository {
  ScriptedTaskRepository(
    this._loaders, {
    this.taskCreator,
    this.taskUpdater,
    this.taskDeleter,
  });

  final List<TaskLoader> _loaders;
  final TaskCreator? taskCreator;
  final TaskUpdater? taskUpdater;
  final TaskDeleter? taskDeleter;
  int calls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  @override
  Future<List<Task>> getTasks() => _loaders[calls++]();

  @override
  void save(Task task) {}

  @override
  Future<Task> createTask(String title, String description, String priority) {
    createCalls++;
    final creator = taskCreator;
    if (creator == null) throw UnimplementedError();
    return creator(title, description, priority);
  }

  @override
  Future<void> updateTask(Task task) {
    updateCalls++;
    final updater = taskUpdater;
    if (updater == null) throw UnimplementedError();
    return updater(task);
  }

  @override
  Future<void> deleteTask(int id) {
    deleteCalls++;
    final deleter = taskDeleter;
    if (deleter == null) throw UnimplementedError();
    return deleter(id);
  }
}

const _tasks = [
  Task(
    id: 1,
    title: 'Leer documentación',
    description: 'Revisar el material de Flutter',
    priority: 'Alta',
    isCompleted: false,
    userId: 1,
  ),
  Task(
    id: 2,
    title: 'Diseñar pantalla',
    description: 'Dibujar la lista de tareas',
    priority: 'Media',
    isCompleted: false,
    userId: 1,
  ),
  Task(
    id: 3,
    title: 'Preparar evidencia',
    description: 'Tomar capturas del avance',
    priority: 'Baja',
    isCompleted: true,
    userId: 1,
  ),
];

Widget _createApp(ScriptedTaskRepository repository) {
  return ChangeNotifierProvider(
    create: (_) => TasksViewModel(repository)..loadTasks(),
    child: const TaskFlowApp(),
  );
}

void _setTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('muestra el indicador hasta recibir la respuesta', (
    tester,
  ) async {
    final response = Completer<List<Task>>();
    final repository = ScriptedTaskRepository([() => response.future]);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(_tasks);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Leer documentación'), findsOneWidget);
  });

  testWidgets('el detalle conserva el título y el id de la tarea remota', (
    tester,
  ) async {
    _setTestViewport(tester);
    final remoteTask = TaskApiTaskMapper.fromJson({
      'id': 2,
      'title': 'quis ut nam facilis et officia qui',
      'completed': false,
      'userId': 1,
    });
    final repository = ScriptedTaskRepository([
      () async => [remoteTask],
    ]);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text(remoteTask.title));
    await tester.pumpAndSettle();

    expect(find.text(remoteTask.title), findsOneWidget);
    final detailContext = tester.element(find.byType(TaskDetailScreen));
    expect(GoRouterState.of(detailContext).uri.path, '/task/2');
  });

  testWidgets('muestra la lista en estado de éxito', (tester) async {
    _setTestViewport(tester);
    final repository = ScriptedTaskRepository([() async => _tasks]);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Leer documentación'), findsOneWidget);
    expect(find.text('Diseñar pantalla'), findsOneWidget);
    expect(find.text('Preparar evidencia'), findsOneWidget);
  });

  testWidgets('muestra el estado vacío sin tareas', (tester) async {
    _setTestViewport(tester);
    final repository = ScriptedTaskRepository([() async => <Task>[]]);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
    expect(find.text('Actualizar'), findsOneWidget);
  });

  testWidgets(
    'mantiene títulos, mensajes y acciones visibles con texto grande',
    (tester) async {
      _setTestViewport(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      void expectVisible(Finder finder) {
        expect(finder, findsOneWidget);
        final viewport = Offset.zero & tester.getSize(find.byType(MaterialApp));
        final rect = tester.getRect(finder);
        expect(
          rect.left,
          greaterThanOrEqualTo(viewport.left),
          reason: '$finder starts left of $viewport at $rect',
        );
        expect(
          rect.top,
          greaterThanOrEqualTo(viewport.top),
          reason: '$finder starts above $viewport at $rect',
        );
        expect(
          rect.right,
          lessThanOrEqualTo(viewport.right),
          reason: '$finder ends right of $viewport at $rect',
        );
        expect(
          rect.bottom,
          lessThanOrEqualTo(viewport.bottom),
          reason: '$finder ends below $viewport at $rect',
        );
      }

      final repository = ScriptedTaskRepository([
        () async => _tasks,
        () async => throw const TaskFailure('El servidor tardó demasiado.'),
        () async => <Task>[],
      ]);
      appRouter.go('/');
      await tester.pumpWidget(_createApp(repository));
      await tester.pumpAndSettle();

      expectVisible(find.text('Mis tareas'));
      expectVisible(find.text('Leer documentación'));
      expectVisible(find.text('Nueva tarea'));
      expectVisible(find.byTooltip('Actualizar tareas'));
      expectVisible(find.byTooltip('Configuración'));
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), 'sin coincidencias');
      await tester.pumpAndSettle();

      expectVisible(find.text('No hay resultados para estos filtros.'));
      expectVisible(find.text('Limpiar filtros'));
      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();

      appRouter.go('/task/1');
      await tester.pumpAndSettle();

      expectVisible(find.text('Detalle de tarea'));
      expectVisible(find.text('Leer documentación'));
      expectVisible(find.byTooltip('Eliminar tarea'));
      expectVisible(find.text('Editar título'));
      expect(tester.takeException(), isNull);

      appRouter.go('/');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Actualizar tareas'));
      await tester.pumpAndSettle();

      expectVisible(find.text('El servidor tardó demasiado.'));
      expectVisible(find.text('Reintentar'));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expectVisible(find.text('Todavía no hay tareas para mostrar.'));
      expectVisible(find.text('Actualizar'));
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('Reintentar recupera la lista sin reiniciar la app', (
    tester,
  ) async {
    _setTestViewport(tester);
    final repository = ScriptedTaskRepository([
      () async => throw StateError('Error de red simulado'),
      () async => _tasks,
    ]);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Ocurrió un problema inesperado.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(repository.calls, 1);

    final app = find.byType(TaskFlowApp);
    expect(app, findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Leer documentación'), findsOneWidget);
    expect(find.text('Ocurrió un problema inesperado.'), findsNothing);
    expect(repository.calls, 2);
    expect(app, findsOneWidget);
  });

  testWidgets('muestra el mensaje de TaskFailure al cargar tareas', (
    tester,
  ) async {
    final repository = ScriptedTaskRepository([
      () async => throw const TaskFailure('El servidor tardó demasiado.'),
    ]);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('El servidor tardó demasiado.'), findsOneWidget);
  });

  testWidgets('deshabilita Guardar y evita crear dos veces', (tester) async {
    final creation = Completer<Task>();
    final repository = ScriptedTaskRepository([
      () async => _tasks,
    ], taskCreator: (_, _, _) => creation.future);

    appRouter.go('/');
    await tester.pumpWidget(_createApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nueva tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Nueva tarea de prueba',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    final saveButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(saveButton.onPressed, isNull);
    expect(repository.createCalls, 1);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(repository.createCalls, 1);

    creation.complete(
      const Task(
        id: 4,
        title: 'Nueva tarea de prueba',
        description: '',
        priority: 'Media',
        isCompleted: false,
        userId: 1,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nueva tarea de prueba'), findsOneWidget);
  });

  test(
    'evita repetir actualizaciones y eliminaciones mientras se guardan',
    () async {
      final update = Completer<void>();
      final deletion = Completer<void>();
      final repository = ScriptedTaskRepository(
        [() async => _tasks],
        taskUpdater: (_) => update.future,
        taskDeleter: (_) => deletion.future,
      );
      final viewModel = TasksViewModel(repository);
      await viewModel.loadTasks();

      final updating = viewModel.updateTask(
        _tasks.first.copyWith(title: 'Título editado'),
      );
      expect(viewModel.isSaving, isTrue);
      await viewModel.updateTask(_tasks.first);
      expect(repository.updateCalls, 1);
      update.complete();
      await updating;
      expect(viewModel.isSaving, isFalse);

      final deleting = viewModel.deleteTask(_tasks.first.id);
      expect(viewModel.isSaving, isTrue);
      await viewModel.deleteTask(_tasks.first.id);
      expect(repository.deleteCalls, 1);
      deletion.complete();
      await deleting;
      expect(viewModel.isSaving, isFalse);
      expect(viewModel.findTask(_tasks.first.id), isNull);
    },
  );
}
