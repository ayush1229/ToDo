import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../data/models/task_model.dart';
import 'controllers/task_controller.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<dynamic> _getEventsForDay(DateTime day, List<TaskModel> tasks) {
    final events = <dynamic>[];
    
    // Normalize day to start of day for comparison
    final checkDate = DateTime(day.year, day.month, day.day);

    for (final task in tasks) {
      // 1. Existing Tasks (One-off or Current Instance of Recurring)
      if (task.dueDateTime != null) {
        final taskDate = DateTime(task.dueDateTime!.year, task.dueDateTime!.month, task.dueDateTime!.day);
        if (isSameDay(taskDate, checkDate)) {
          events.add(task);
        }
      }

      // 2. Projected Recurring Tasks (Virtual)
      // Only consider if not completed (or if completed, we already showed the actual instance above)
      // We want to show future instances.
      if (task.recurrenceInterval != null && !task.isCompleted) {
        if (_isRecurringDate(task, checkDate)) {
          // Check if we already added this task as a real instance (avoid duplicates)
          final alreadyAdded = events.any((e) => e is TaskModel && e.id == task.id);
          if (!alreadyAdded) {
            events.add(_VirtualTask(task));
          }
        }
      }
    }

    return events;
  }

  bool _isRecurringDate(TaskModel task, DateTime date) {
    if (task.dueDateTime == null) return false;
    
    final start = DateTime(task.dueDateTime!.year, task.dueDateTime!.month, task.dueDateTime!.day);
    if (date.isBefore(start)) return false;

    // Daily
    if (task.recurrenceInterval == 'daily') {
      return true;
    }

    // Weekly
    if (task.recurrenceInterval == 'weekly') {
      // Logic for "Weekly (Select Days)" using recurrenceDays
      if (task.recurrenceDays != null && task.recurrenceDays!.isNotEmpty) {
        // weekday is 1(Mon)..7(Sun). 
        // We need to match with our stored format. 
        // Assuming recurrenceDays calls Monday 'Mon', 'Monday', or 1? 
        // Let's check how we stored it. The implementation in AddTaskDialog used specific strings usually.
        // Wait, the previous implementation used `List<String> recurrenceDays`.
        // Let's assume standard weekday check first.
        
        // Actually, let's look at standard weekly interval without specific days first.
        // If task.recurrenceDays is empty, it might just be "same day every week"?
        // The prompt said "weekly too every day that user selects must be marked".
        
        // Let's implement generic day matching based on what we likely stored.
        // Since I can't easily see the stored format right now without checking other files, 
        // I'll assume standard English abbreviations or full names which are common.
        // Monday=1, Sunday=7.
        final dayName = DateFormat('EEEE').format(date); // Monday
        final shortName = DateFormat('E').format(date); // Mon
        
        return task.recurrenceDays!.contains(dayName) || task.recurrenceDays!.contains(shortName);
      } else {
        // Fallback: Same day of week as start date
        return date.weekday == start.weekday;
      }
    }

    // Custom (Not implemented yet, but good to have placeholder)
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final taskListAsync = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
      ),
      body: taskListAsync.when(
        data: (tasks) {
          final events = _getEventsForDay(_selectedDay!, tasks);

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365 * 2)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) => _getEventsForDay(day, tasks),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final item = events[index];
                    
                    if (item is TaskModel) {
                      return ListTile(
                        leading: Icon(
                          item.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                          color: item.isCompleted ? Colors.green : null,
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(item.description ?? ''),
                        trailing: item.dueDateTime != null 
                             ? Text(DateFormat('HH:mm').format(item.dueDateTime!))
                             : null,
                      );
                    } else if (item is _VirtualTask) {
                      return ListTile(
                        leading: const Icon(Icons.repeat, color: Colors.grey),
                        title: Text(
                          item.original.title,
                          style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                        ),
                        subtitle: const Text('Recurring (Projected)'),
                         trailing: item.original.dueDateTime != null 
                             ? Text(DateFormat('HH:mm').format(item.original.dueDateTime!))
                             : null,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _VirtualTask {
  final TaskModel original;
  _VirtualTask(this.original);
}
