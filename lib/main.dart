import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_flow/app/taskflow_app.dart';
import 'package:task_flow/features/tasks/data/remote_task_repository.dart';
import 'package:task_flow/features/tasks/data/task_api_service.dart';
import 'package:task_flow/features/tasks/presentation/tasks_view_model.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          TasksViewModel(RemoteTaskRepository(TaskApiService()))..loadTasks(),
      child: const TaskFlowApp(),
    ),
  );
}
