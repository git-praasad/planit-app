import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../providers/task_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/user_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: AppColors.backgroundGradient)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _buildStatCards(context),
                  const SizedBox(height: 20),
                  _buildDailyFocus(context),
                  const SizedBox(height: 28),
                  _buildTasksHeader(context),
                  const SizedBox(height: 14),
                  _buildTaskList(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good morning,';
    } else if (hour < 17) {
      greeting = 'Good afternoon,';
    } else {
      greeting = 'Good evening,';
    }

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Colors.orange.shade200, Colors.orange.shade100],
            ),
          ),
          child: Center(
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'A',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              Text(
                user.name,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => context.push('/settings'),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.glassFill,
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Icon(Icons.settings_outlined,
                color: AppColors.textSecondary, size: 22),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCards(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final taskProvider = context.watch<TaskProvider>();

    return Row(
      children: [
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.account_balance_wallet,
                          color: AppColors.accentBlue, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'EXPENSES',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            letterSpacing: 1.2,
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '₹${expenseProvider.totalSpent.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      expenseProvider.totalSpent > 100
                          ? Icons.trending_down
                          : Icons.trending_up,
                      color: expenseProvider.totalSpent > 100
                          ? AppColors.accentRed
                          : AppColors.accentGreen,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${expenseProvider.expenses.length} transactions',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassContainer(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.accentOrange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.local_fire_department,
                          color: AppColors.accentOrange, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'TASKS',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            letterSpacing: 1.2,
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${taskProvider.completedTasks}/${taskProvider.totalTasks}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: AppColors.accentGreen, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${taskProvider.pendingTasks} remaining',
                      style: const TextStyle(
                          color: AppColors.accentGreen, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyFocus(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final pct = taskProvider.completionPercentage;
    final pctInt = (pct * 100).round();

    return GlassContainer(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Focus',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  taskProvider.todayTasks.isEmpty
                      ? 'No tasks scheduled for today.\nAdd a task to get started!'
                      : "You've completed $pctInt% of\nyour target goals today.",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => context.go('/calendar'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: AppColors.blueGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'View Details',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 90,
            height: 90,
            child: CustomPaint(
              painter: _ProgressRingPainter(pct),
              child: Center(
                child: Text(
                  '$pctInt%',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksHeader(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Today's Tasks (${taskProvider.todayTasks.length})",
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        GestureDetector(
          onTap: () => context.go('/calendar'),
          child: const Text(
            'See all',
            style: TextStyle(
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final todayTasks = taskProvider.todayTasks;

    if (todayTasks.isEmpty) {
      return GlassContainer(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.task_alt, color: AppColors.textMuted, size: 40),
              const SizedBox(height: 12),
              Text(
                'No tasks for today',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tap + to add a task',
                style: TextStyle(color: AppColors.accentBlue, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: todayTasks.map((task) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => taskProvider.toggleTask(task.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: task.isDone
                          ? AppColors.accentBlue
                          : Colors.transparent,
                      border: Border.all(
                        color: task.isDone
                            ? AppColors.accentBlue
                            : AppColors.textMuted,
                        width: 2,
                      ),
                    ),
                    child: task.isDone
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          color: task.isDone
                              ? AppColors.textMuted
                              : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        task.subtitle,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontStyle: task.isDone
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => taskProvider.deleteTask(task.id),
                  child: const Icon(Icons.close,
                      color: AppColors.textMuted, size: 18),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  _ProgressRingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    final bgPaint = Paint()
      ..color = AppColors.glassBorder
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = AppColors.accentBlue
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
