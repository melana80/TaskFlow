import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de tarea'),
        actions: [
          if (task != null) ...[
            IconButton(
              tooltip: 'Eliminar tarea',
              onPressed: viewModel.isSaving
                  ? null
                  : () => _confirmDelete(context, task),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Text('Prioridad: ${task.priority}'),
                Text(
                  task.isCompleted ? 'Estado: completada' : 'Estado: pendiente',
                ),
                Text('Usuario: ${task.userId}'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _editTitle(context, task),
                  child: const Text('Editar título'),
                ),
                ElevatedButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () {
                          context.read<TasksViewModel>().toggleCompleted(
                            task.id,
                          );
                        },
                  child: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _editTitle(BuildContext context, Task task) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _EditTaskTitleDialog(task: task),
    );

    if (updated == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tarea actualizada')));
    }
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteTaskDialog(task: task),
    );
    if (deleted == true && context.mounted) context.pop();
  }
}

class _EditTaskTitleDialog extends StatefulWidget {
  const _EditTaskTitleDialog({required this.task});

  final Task task;

  @override
  State<_EditTaskTitleDialog> createState() => _EditTaskTitleDialogState();
}

class _EditTaskTitleDialogState extends State<_EditTaskTitleDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.task.title);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveTitle() async {
    final title = _controller.text.trim();
    if (title.length < 3 || context.read<TasksViewModel>().isSaving) return;

    try {
      await context.read<TasksViewModel>().updateTask(
        widget.task.copyWith(title: title),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No se pudo actualizar')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<TasksViewModel>().isSaving;

    return AlertDialog(
      title: const Text('Editar título'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Título'),
        onSubmitted: (_) {
          if (!isSaving) _saveTitle();
        },
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: isSaving ? null : _saveTitle,
          child: isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}

class _DeleteTaskDialog extends StatefulWidget {
  const _DeleteTaskDialog({required this.task});

  final Task task;

  @override
  State<_DeleteTaskDialog> createState() => _DeleteTaskDialogState();
}

class _DeleteTaskDialogState extends State<_DeleteTaskDialog> {
  Future<void> _deleteTask() async {
    if (context.read<TasksViewModel>().isSaving) return;

    try {
      await context.read<TasksViewModel>().deleteTask(widget.task.id);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la tarea')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<TasksViewModel>().isSaving;

    return AlertDialog(
      title: const Text('Eliminar tarea'),
      content: Text('¿Eliminar ${widget.task.title}?'),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: isSaving ? null : _deleteTask,
          child: isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Eliminar'),
        ),
      ],
    );
  }
}
