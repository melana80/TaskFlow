import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'task_search_controls.dart';
import 'tasks_view_model.dart';

const _pageBackground = Color(0xFFF9F8FC);
const _cardBorder = Color(0xFFE2E0E7);

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        title: const Text('Mis tareas'),
        backgroundColor: _pageBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: const Color(0xFF17171D),
          fontWeight: FontWeight.w700,
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: viewModel.isLoading || viewModel.isSaving
                ? null
                : () => context.read<TasksViewModel>().loadTasks(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _buildBody(context, viewModel),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: viewModel.isSaving ? null : () => context.push<void>('/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
        backgroundColor: const Color(0xFF6258D9),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildBody(BuildContext context, TasksViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<TasksViewModel>().loadTasks(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (viewModel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Todavía no hay tareas para mostrar.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<TasksViewModel>().loadTasks(),
              child: const Text('Actualizar'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const TaskSearchControls(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFECEAF1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Text(
                  'Pendientes (${viewModel.tasks.where((task) => !task.isCompleted).length})',
                  style: const TextStyle(
                    color: Color(0xFF34323D),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (viewModel.visibleTasks.isEmpty)
          const Expanded(
            child: Center(child: Text('No hay resultados para estos filtros.')),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<TasksViewModel>().loadTasks(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: viewModel.visibleTasks.length,
                itemBuilder: (context, index) {
                  final task = viewModel.visibleTasks[index];
                  return Card(
                    color: _pageBackground,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                      side: const BorderSide(color: _cardBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/task/${task.id}'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: task.isCompleted
                                  ? 'Marcar como pendiente'
                                  : 'Marcar como completada',
                              onPressed: viewModel.isSaving
                                  ? null
                                  : () => context
                                        .read<TasksViewModel>()
                                        .toggleCompleted(task.id),
                              icon: Icon(
                                task.isCompleted
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 27,
                                color: task.isCompleted
                                    ? const Color(0xFF6258D9)
                                    : const Color(0xFF55545D),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF1E1D24),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  _PriorityBadge(priority: task.priority),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.chevron_right,
                              color: Color(0xFF45434D),
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final normalizedPriority = priority.toLowerCase();
    final (label, icon, foreground, background) = switch (normalizedPriority) {
      'alta' => (
        priority,
        Icons.error,
        const Color(0xFFB63F48),
        const Color(0xFFF9E2E3),
      ),
      'media' => (
        priority,
        Icons.bar_chart,
        const Color(0xFF9A641F),
        const Color(0xFFF8EBD6),
      ),
      'baja' => (
        priority,
        Icons.arrow_downward,
        const Color(0xFF28718A),
        const Color(0xFFDDEFF4),
      ),
      _ => (
        priority,
        Icons.info_outline,
        const Color(0xFF55545D),
        const Color(0xFFECEAF1),
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: foreground),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
