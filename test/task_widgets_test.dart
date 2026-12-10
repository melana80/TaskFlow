import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_detail_screen.dart';
import 'package:task_flow/features/tasks/presentation/task_form_screen.dart';
import 'package:task_flow/features/tasks/presentation/task_list_screen.dart';
import 'package:task_flow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class _FailingTaskRepository extends FakeTaskRepository {
  _FailingTaskRepository()
    : super([
        const Task(
          id: 1,
          title: 'Tarea de prueba',
          description: 'Descripción',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
      ]);

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    throw StateError('Error de creación simulado');
  }

  @override
  Future<void> updateTask(Task task) async {
    throw StateError('Error de actualización simulado');
  }

  @override
  Future<void> deleteTask(int id) async {
    throw StateError('Error de eliminación simulado');
  }
}

void main() {
  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(
      find.text('Escribe un título para identificar la tarea.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    addTearDown(model.dispose);
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);
  });

  testWidgets('formulario muestra un error si falla la creación', (
    tester,
  ) async {
    final model = TasksViewModel(_FailingTaskRepository());
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'Tarea nueva');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo crear la tarea'), findsOneWidget);
  });

  testWidgets('detalle muestra errores al editar y eliminar', (tester) async {
    final model = TasksViewModel(_FailingTaskRepository());
    addTearDown(model.dispose);
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskDetailScreen(taskId: 1)),
      ),
    );

    await tester.tap(find.text('Editar título'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Título nuevo');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo actualizar'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar tarea'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo eliminar la tarea'), findsOneWidget);
  });
}
