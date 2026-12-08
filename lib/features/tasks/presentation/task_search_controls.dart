import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskSearchControls extends StatefulWidget {
  const TaskSearchControls({super.key});

  @override
  State<TaskSearchControls> createState() => _TaskSearchControlsState();
}

class _TaskSearchControlsState extends State<TaskSearchControls> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: 'Buscar por título',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        context.read<TasksViewModel>().setQuery('');
                      },
                      tooltip: 'Limpiar búsqueda',
                    )
                  : null,
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) =>
                context.read<TasksViewModel>().setQuery(value),
            textInputAction: TextInputAction.search,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Solo pendientes'),
            subtitle: const Text('Ocultar tareas completadas'),
            value: viewModel.onlyPending,
            onChanged: (value) =>
                context.read<TasksViewModel>().setOnlyPending(value),
            secondary: Icon(
              viewModel.onlyPending
                  ? Icons.pending
                  : Icons.check_circle_outline,
            ),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpiar filtros'),
              onPressed: (viewModel.query.isNotEmpty || viewModel.onlyPending)
                  ? () {
                      _controller.clear();
                      context.read<TasksViewModel>().clearFilters();
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
