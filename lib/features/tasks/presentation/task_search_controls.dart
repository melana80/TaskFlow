import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskSearchControls extends StatefulWidget {
  const TaskSearchControls({super.key});
  @override
  State<TaskSearchControls> createState() => _TaskSearchControlsState();
}

class _TaskSearchControlsState extends State<TaskSearchControls> {
  late final TextEditingController _search;
  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: context.read<TasksViewModel>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksViewModel>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              hintText: 'Buscar por título',
              prefixIcon: Icon(Icons.search),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.symmetric(vertical: 17),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(15)),
                borderSide: BorderSide(color: Color(0xFFBDBAC5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(15)),
                borderSide: BorderSide(color: Color(0xFF6258D9), width: 1.5),
              ),
            ),
            onChanged: context.read<TasksViewModel>().setQuery,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text('Solo pendientes', style: TextStyle(fontSize: 15)),
              ),
              Switch(
                value: model.onlyPending,
                activeTrackColor: const Color(0xFF6258D9),
                onChanged: context.read<TasksViewModel>().setOnlyPending,
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {
                  _search.clear();
                  context.read<TasksViewModel>().clearFilters();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF4F4A83),
                  side: const BorderSide(color: Color(0xFFD8D5DF)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 42),
                ),
                child: const Text('Limpiar filtros'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
