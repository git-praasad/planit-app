import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../providers/task_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final selectedTasks = taskProvider.tasksForDate(_selectedDay);
    final daysWithTasks = taskProvider.daysWithTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
              decoration:
                  const BoxDecoration(gradient: AppColors.backgroundGradient)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calendar',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${taskProvider.todayTasks.length} tasks today',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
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
                  ),
                  const SizedBox(height: 20),

                  // Calendar
                  GlassContainer(
                    padding: const EdgeInsets.all(12),
                    child: TableCalendar(
                      firstDay: DateTime.utc(2024, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      calendarFormat: _calendarFormat,
                      onFormatChanged: (format) =>
                          setState(() => _calendarFormat = format),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      eventLoader: (day) {
                        final d =
                            DateTime(day.year, day.month, day.day);
                        return daysWithTasks.contains(d) ? ['task'] : [];
                      },
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        defaultTextStyle:
                            const TextStyle(color: Colors.white, fontSize: 14),
                        weekendTextStyle:
                            const TextStyle(color: Colors.white70, fontSize: 14),
                        todayDecoration: BoxDecoration(
                          color: AppColors.accentBlue.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle:
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        selectedDecoration: const BoxDecoration(
                          color: AppColors.accentBlue,
                          shape: BoxShape.circle,
                        ),
                        selectedTextStyle: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700),
                        markerDecoration: const BoxDecoration(
                          color: AppColors.accentOrange,
                          shape: BoxShape.circle,
                        ),
                        markerSize: 5,
                        markersMaxCount: 1,
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16),
                        leftChevronIcon: Icon(Icons.chevron_left,
                            color: AppColors.textSecondary),
                        rightChevronIcon: Icon(Icons.chevron_right,
                            color: AppColors.textSecondary),
                      ),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                        weekendStyle: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Schedule header
                  _scheduleHeader(context),
                  const SizedBox(height: 14),

                  // Tasks for selected day
                  if (selectedTasks.isEmpty)
                    GlassContainer(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.event_available,
                                color: AppColors.textMuted, size: 36),
                            const SizedBox(height: 8),
                            Text(
                              'No tasks on this day',
                              style:
                                  TextStyle(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...selectedTasks.map((task) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassContainer(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: _priorityColor(task.priority),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                      const SizedBox(height: 2),
                                      Text(
                                        task.time ?? 'All day',
                                        style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      taskProvider.toggleTask(task.id),
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: task.isDone
                                          ? AppColors.accentGreen
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: task.isDone
                                            ? AppColors.accentGreen
                                            : AppColors.textMuted,
                                        width: 2,
                                      ),
                                    ),
                                    child: task.isDone
                                        ? const Icon(Icons.check,
                                            color: Colors.white, size: 16)
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleHeader(BuildContext context) {
    final now = DateTime.now();
    final sel = DateTime(
        _selectedDay.year, _selectedDay.month, _selectedDay.day);
    final today = DateTime(now.year, now.month, now.day);
    String label;
    if (sel == today) {
      label = "Today's Schedule";
    } else if (sel == today.add(const Duration(days: 1))) {
      label = "Tomorrow's Schedule";
    } else {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      label = '${months[_selectedDay.month - 1]} ${_selectedDay.day} Schedule';
    }

    return Text(
      label,
      style: Theme.of(context)
          .textTheme
          .titleLarge
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  Color _priorityColor(dynamic priority) {
    switch (priority.toString()) {
      case 'TaskPriority.high':
        return AppColors.accentRed;
      case 'TaskPriority.medium':
        return AppColors.accentOrange;
      default:
        return AppColors.accentGreen;
    }
  }
}
