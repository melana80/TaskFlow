import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_flow/app/taskflow_app.dart';
import 'package:task_flow/features/tasks/data/local_task_repository.dart';
import 'package:task_flow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TasksViewModel(LocalTaskRepository())..loadTasks(),
      child: const TaskFlowApp(),
    ),
  );
}
