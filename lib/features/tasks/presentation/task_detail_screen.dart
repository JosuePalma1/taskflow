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
        actions: task == null
            ? null
            : [
                IconButton(
                  tooltip: 'Editar título',
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _editTitle(context, task),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Eliminar tarea',
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _confirmDelete(context, task),
                  icon: const Icon(Icons.delete_outline),
                ),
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
                      : () => context.read<TasksViewModel>().toggleCompleted(
                          task.id,
                        ),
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
    if (updated != true || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tarea actualizada')));
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteTaskDialog(task: task),
    );
    if (deleted == true && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        messenger.removeCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(content: Text('Tarea eliminada')),
        );
      });
    }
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
  String? _errorMessage;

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

  Future<void> _save() async {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      setState(() => _errorMessage = 'El título no puede estar vacío.');
      return;
    }

    final viewModel = context.read<TasksViewModel>();
    if (viewModel.isSaving) return;
    setState(() => _errorMessage = null);

    try {
      await viewModel.updateTask(widget.task.copyWith(title: title));
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'No se pudo actualizar la tarea.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<TasksViewModel>().isSaving;
    return AlertDialog(
      title: const Text('Editar título'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            enabled: !isSaving,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: isSaving ? null : _save,
          child: isSaving
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('Guardando...'),
                  ],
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
  String? _errorMessage;

  Future<void> _delete() async {
    final viewModel = context.read<TasksViewModel>();
    if (viewModel.isSaving) return;
    setState(() => _errorMessage = null);

    try {
      await viewModel.deleteTask(widget.task.id);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'No se pudo eliminar la tarea.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<TasksViewModel>().isSaving;
    return AlertDialog(
      title: const Text('Eliminar tarea'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('¿Eliminar ${widget.task.title}?'),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: isSaving ? null : _delete,
          child: isSaving
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text('Eliminando...'),
                  ],
                )
              : const Text('Eliminar'),
        ),
      ],
    );
  }
}
