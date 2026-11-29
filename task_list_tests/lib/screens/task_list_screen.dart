import 'package:flutter/material.dart';

import '../services/task_service.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key, required this.taskService});

  final TaskService taskService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: taskService,
      builder: (context, _) {
        final tasks = taskService.tasks;
        final doneCount = taskService.doneCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Список завдань'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Semantics(
                    identifier: 'task_counter',
                    child: Text(
                      '$doneCount/${tasks.length}',
                      key: const Key('task_counter'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: tasks.isEmpty
              ? const Center(child: Text('Завдань поки немає'))
              : ListView.separated(
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskTile(
                      task: task,
                      onToggle: () => taskService.toggleTask(task.id),
                      onDismissed: () => taskService.removeTask(task.id),
                    );
                  },
                ),
          floatingActionButton: Semantics(
            identifier: 'add_task_fab',
            child: FloatingActionButton(
              key: const Key('add_task_fab'),
              onPressed: () async {
                final added = await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => AddTaskScreen(taskService: taskService),
                  ),
                );
                if (added == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Завдання додано')),
                  );
                }
              },
              tooltip: 'Додати завдання',
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }
}
