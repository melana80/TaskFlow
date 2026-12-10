import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class _FailingTaskRepository extends FakeTaskRepository {
  _FailingTaskRepository() : super([]);

  @override
  Future<List<Task>> getTasks() async {
    throw StateError('Error de carga simulado');
  }
}

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('expone un mensaje de error si falla la carga de tareas', () async {
    final model = TasksViewModel(_FailingTaskRepository());
    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, 'Ocurrió un problema inesperado.');
  });

  test('filtra tareas por texto y estado, y permite limpiar filtros', () async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Comprar leche',
          description: '',
          priority: 'normal',
          isCompleted: false,
          userId: 1,
        ),
        const Task(
          id: 2,
          title: 'Comprar pan',
          description: '',
          priority: 'normal',
          isCompleted: true,
          userId: 1,
        ),
        const Task(
          id: 3,
          title: 'Llamar',
          description: '',
          priority: 'normal',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );
    addTearDown(model.dispose);

    await model.loadTasks();
    model.setQuery('  COMPRAR  ');
    model.setOnlyPending(true);

    expect(model.visibleTasks.map((task) => task.id), [1]);

    model.clearFilters();

    expect(model.query, isEmpty);
    expect(model.onlyPending, isFalse);
    expect(model.visibleTasks.map((task) => task.id), [1, 2, 3]);
  });
}
