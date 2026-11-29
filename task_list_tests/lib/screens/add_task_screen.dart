import 'package:flutter/material.dart';

import '../services/task_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, required this.taskService});

  final TaskService taskService;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!widget.taskService.addTask(_titleController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося зберегти завдання')),
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Додати завдання')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Semantics.identifier — стабільний локатор для Maestro.
              Semantics(
                identifier: 'task_title_field',
                child: TextFormField(
                  key: const Key('task_title_field'),
                  controller: _titleController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Назва завдання',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Введіть назву завдання';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submitForm(),
                ),
              ),
              const SizedBox(height: 16),
              Semantics(
                identifier: 'add_task_button',
                child: FilledButton(
                  key: const Key('add_task_button'),
                  onPressed: _submitForm,
                  child: const Text('Додати'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
