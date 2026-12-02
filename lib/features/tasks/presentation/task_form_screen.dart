import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

const _priorities = ['Alta', 'Media', 'Baja'];

class TaskDraft {
  const TaskDraft(this.title, this.description, this.priority, {this.dueDate});

  final String title;
  final String description;
  final String priority;
  final DateTime? dueDate;
}

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  String? _priority;
  DateTime? _dueDate;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 5, 12, 31),
      helpText: 'Elige la fecha límite',
      cancelText: 'Cancelar',
      confirmText: 'Seleccionar',
    );

    if (selectedDate == null || !mounted) return;
    setState(() => _dueDate = DateUtils.dateOnly(selectedDate));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<TasksViewModel>();
    if (viewModel.isSaving) return;

    final draft = TaskDraft(
      _title.text.trim(),
      _description.text.trim(),
      _priority!,
      dueDate: _dueDate,
    );

    try {
      await viewModel.createTask(
        draft.title,
        draft.description,
        draft.priority,
      );
      if (mounted) context.pop(draft);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo crear la tarea')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<TasksViewModel>().isSaving;
    final dueDateLabel = _dueDate == null
        ? 'Sin fecha límite seleccionada.'
        : 'Fecha límite: ${MaterialLocalizations.of(context).formatMediumDate(_dueDate!)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva tarea')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const ValueKey('task-title'),
              controller: _title,
              decoration: const InputDecoration(labelText: 'Título'),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                final title = value?.trim() ?? '';
                if (title.isEmpty) {
                  return 'Agrega un título para identificar la tarea.';
                }
                if (title.length < 3) {
                  return 'El título necesita al menos 3 caracteres.';
                }
                return null;
              },
            ),
            TextFormField(
              key: const ValueKey('task-description'),
              controller: _description,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                final description = value?.trim() ?? '';
                if (description.isEmpty) {
                  return 'Agrega una descripción para explicar el pendiente.';
                }
                if (description.length < 5) {
                  return 'La descripción necesita al menos 5 caracteres.';
                }
                return null;
              },
            ),
            DropdownButtonFormField<String>(
              key: const ValueKey('task-priority'),
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Prioridad'),
              items: _priorities
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              validator: (value) => _priorities.contains(value)
                  ? null
                  : 'Selecciona una prioridad para continuar.',
              onChanged: isSaving
                  ? null
                  : (value) => setState(() => _priority = value),
            ),
            const SizedBox(height: 16),
            Text(dueDateLabel),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: isSaving ? null : _selectDueDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _dueDate == null
                    ? 'Elegir fecha límite (opcional)'
                    : 'Cambiar fecha límite',
              ),
            ),
            if (_dueDate != null)
              TextButton.icon(
                onPressed: isSaving
                    ? null
                    : () => setState(() => _dueDate = null),
                icon: const Icon(Icons.close),
                label: const Text('Quitar fecha'),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isSaving ? null : () => context.pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: isSaving ? null : _submit,
                    child: isSaving
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('Guardando...'),
                            ],
                          )
                        : const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
