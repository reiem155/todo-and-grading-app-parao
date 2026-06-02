// lib/presentation/screens/todo/todo_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/todo.dart';
import '../../providers/todo_provider.dart';
import 'add_todo_sheet.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      final provider = context.read<TodoProvider>();
      switch (_tabController.index) {
        case 0:
          provider.setFilter(TodoFilter.all);
          break;
        case 1:
          provider.setFilter(TodoFilter.pending);
          break;
        case 2:
          provider.setFilter(TodoFilter.inProgress);
          break;
        case 3:
          provider.setFilter(TodoFilter.completed);
          break;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              _buildAppBar(provider),
              _buildStatsRow(provider),
              _buildTabBar(),
            ],
            body: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent))
                : provider.todos.isEmpty
                    ? _buildEmptyState()
                    : _buildTodoList(provider),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddTodo(context),
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.primary,
            icon: const Icon(Icons.add_rounded),
            label: Text(
              'New Task',
              style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(TodoProvider provider) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.surface,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Tasks',
            style: GoogleFonts.syne(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '${provider.todos.length} tasks total',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.sync, color: AppColors.textSecondary),
          onPressed: () => provider.syncPending(),
          tooltip: 'Sync to Firebase',
        ),
      ],
    );
  }

  Widget _buildStatsRow(TodoProvider provider) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          children: [
            _StatChip(
              label: 'Pending',
              count: provider.pendingCount,
              color: AppColors.warning,
            ),
            const SizedBox(width: 8),
            _StatChip(
              label: 'In Progress',
              count: provider.inProgressCount,
              color: AppColors.info,
            ),
            const SizedBox(width: 8),
            _StatChip(
              label: 'Done',
              count: provider.completedCount,
              color: AppColors.success,
            ),
            const SizedBox(width: 8),
            if (provider.overdueCount > 0)
              _StatChip(
                label: 'Overdue',
                count: provider.overdueCount,
                color: AppColors.error,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabBarDelegate(
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicator: UnderlineTabIndicator(
            borderSide: const BorderSide(color: AppColors.accent, width: 2),
            borderRadius: BorderRadius.circular(2),
          ),
          labelColor: AppColors.accent,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: GoogleFonts.spaceGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'In Progress'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
    );
  }

  Widget _buildTodoList(TodoProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: provider.todos.length,
      itemBuilder: (context, index) {
        return _TodoCard(
          todo: provider.todos[index],
          onStatusChange: (status) =>
              provider.updateStatus(provider.todos[index].id, status),
          onDelete: () => provider.deleteTodo(provider.todos[index].id),
          onEdit: () => _showEditTodo(context, provider.todos[index]),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.task_alt_rounded,
            size: 64,
            color: AppColors.textMuted.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks here',
            style: GoogleFonts.syne(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first task',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTodo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTodoSheet(),
    );
  }

  void _showEditTodo(BuildContext context, Todo todo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTodoSheet(existingTodo: todo),
    );
  }
}

class _TodoCard extends StatelessWidget {
  final Todo todo;
  final ValueChanged<String> onStatusChange;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _TodoCard({
    required this.todo,
    required this.onStatusChange,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(todo.status);
    final isOverdue = todo.isOverdue;

    return Slidable(
      key: ValueKey(todo.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: AppColors.info,
            foregroundColor: Colors.white,
            icon: Icons.edit_outlined,
            label: 'Edit',
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            label: 'Delete',
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOverdue
                ? AppColors.error.withValues(alpha: 0.4)
                : statusColor.withValues(alpha: 0.2),
          ),
        ),
        child: InkWell(
          onTap: () => _showStatusPicker(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        todo.taskName,
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: todo.status == 'completed'
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                          decoration: todo.status == 'completed'
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusBadge(status: todo.status),
                  ],
                ),
                if (todo.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    todo.description,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 12,
                      color: isOverdue ? AppColors.error : AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isOverdue
                          ? 'Overdue · ${DateFormat('MMM d').format(todo.deadline)}'
                          : todo.isDueToday
                              ? 'Due Today'
                              : 'Due ${DateFormat('MMM d, y').format(todo.deadline)}',
                      style: GoogleFonts.spaceMono(
                        fontSize: 10,
                        color:
                            isOverdue ? AppColors.error : AppColors.textMuted,
                        fontWeight:
                            isOverdue ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    const Spacer(),
                    if (!todo.syncedToFirebase)
                      const Icon(Icons.cloud_off,
                          size: 12, color: AppColors.textMuted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update Status',
              style: GoogleFonts.syne(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _StatusOption(
              label: 'Pending',
              value: AppConstants.statusPending,
              color: AppColors.warning,
              current: todo.status,
              onTap: () {
                onStatusChange(AppConstants.statusPending);
                Navigator.pop(context);
              },
            ),
            _StatusOption(
              label: 'In Progress',
              value: AppConstants.statusInProgress,
              color: AppColors.info,
              current: todo.status,
              onTap: () {
                onStatusChange(AppConstants.statusInProgress);
                Navigator.pop(context);
              },
            ),
            _StatusOption(
              label: 'Completed',
              value: AppConstants.statusCompleted,
              color: AppColors.success,
              current: todo.status,
              onTap: () {
                onStatusChange(AppConstants.statusCompleted);
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'in_progress':
        return AppColors.info;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.warning;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'in_progress' => ('In Progress', AppColors.info),
      'completed' => ('Done', AppColors.success),
      _ => ('Pending', AppColors.warning),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.spaceMono(
          fontSize: 9,
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String current;
  final VoidCallback onTap;

  const _StatusOption({
    required this.label,
    required this.value,
    required this.color,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = current == value;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
      title: Text(
        label,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          color: isSelected ? color : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      trailing:
          isSelected ? Icon(Icons.check_circle, color: color, size: 20) : null,
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style: GoogleFonts.syne(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  Widget build(context, shrinkOffset, overlapsContent) {
    return Container(
      color: AppColors.surface,
      child: tabBar,
    );
  }

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) => false;
}
