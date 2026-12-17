import 'package:material_ui/material_ui.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../controllers/tasks_controller.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/task_summary_card.dart';
import '../widgets/task_tile.dart';

/// Layar utama Papan Tugas.
///
/// Repository diterima lewat konstruktor (bukan dibuat di dalam widget) supaya
/// pengujian dapat menggantinya dengan fake. Seluruh keadaan layar dikelola
/// [TasksController]; widget hanya merender dan meneruskan aksi pengguna.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key, required this.repository});

  final TaskRepository repository;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  late final TasksController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TasksController(widget.repository);
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAddDialog() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AddTaskDialog(
        onSubmit: (title, category) =>
            _controller.add(title: title, category: category),
      ),
    );

    if (added == true && mounted) {
      _showMessage('Tugas baru ditambahkan ke papan.');
    }
  }

  Future<void> _toggleTask(Task task) async {
    final success = await _controller.toggle(task);
    if (!success && mounted) {
      _showMessage('Status tugas gagal disimpan. Coba lagi.');
    }
  }

  Future<void> _deleteTask(Task task) async {
    final success = await _controller.remove(task);
    if (!mounted) return;
    _showMessage(
      success
          ? 'Tugas "${task.title}" dihapus.'
          : 'Tugas gagal dihapus. Coba lagi.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final state = _controller.state;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: TaskSummaryCard(
                        doneCount: state.doneCount,
                        totalCount: state.totalCount,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SegmentedButton<TaskFilter>(
                        key: const Key('task-filter'),
                        showSelectedIcon: false,
                        segments: [
                          for (final filter in TaskFilter.values)
                            ButtonSegment<TaskFilter>(
                              value: filter,
                              label: Text(filter.label),
                            ),
                        ],
                        selected: {state.filter},
                        onSelectionChanged: (selection) =>
                            _controller.setFilter(selection.first),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: _buildBody(state)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-task-fab'),
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah tugas'),
      ),
    );
  }

  Widget _buildBody(TasksState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(key: Key('tasks-loading')),
      );
    }

    if (state.hasError) {
      return _ErrorPanel(
        message: state.errorMessage!,
        onRetry: _controller.load,
      );
    }

    final visibleTasks = state.visibleTasks;
    if (visibleTasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: _controller.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 56),
            _EmptyState(filter: state.filter),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _controller.load,
      child: ListView.builder(
        key: const Key('task-list'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        itemCount: visibleTasks.length,
        itemBuilder: (context, index) {
          final task = visibleTasks[index];
          return TaskTile(
            task: task,
            onToggle: () => _toggleTask(task),
            onDelete: () => _deleteTask(task),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Papan Tugas',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Week 12 · Testing & Quality Assurance',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'QA LAB',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final TaskFilter filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, title, subtitle) = switch (filter) {
      TaskFilter.all => (
        Icons.checklist_rtl_rounded,
        'Belum ada tugas',
        'Ketuk "Tambah tugas" untuk mengisi papan.',
      ),
      TaskFilter.active => (
        Icons.task_alt_rounded,
        'Tidak ada tugas aktif',
        'Semua tugas pada papan sudah selesai.',
      ),
      TaskFilter.done => (
        Icons.hourglass_empty_rounded,
        'Belum ada tugas selesai',
        'Selesaikan satu tugas untuk melihatnya di sini.',
      ),
    };

    return Column(
      key: const Key('tasks-empty'),
      children: [
        Icon(icon, size: 46, color: theme.colorScheme.outline),
        const SizedBox(height: 12),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              key: const Key('retry-button'),
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
