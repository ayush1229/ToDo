import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'controllers/task_controller.dart';
import '../../tags/presentation/controllers/tag_controller.dart';
import '../../tags/data/models/tag_model.dart';
import '../../tags/presentation/tags_screen.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../search/presentation/search_screen.dart';
import '../data/models/task_model.dart';
import '../../reminders/data/models/reminder_model.dart';
import '../../gamification/presentation/helpers/gamification_helper.dart';
import '../../gamification/presentation/widgets/gamification_result_widget.dart';
import 'calendar_screen.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskListAsync = ref.watch(taskListProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tasks'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Completed'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.label),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TagsScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.calendar_month),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CalendarScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.bar_chart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                );
              },
            ),
          ],
        ),
        body: taskListAsync.when(
          data: (tasks) {
            if (tasks.isEmpty) {
              return const Center(child: Text('No tasks yet. Add one!'));
            }
            
            // Split tasks
            final pendingTasks = tasks.where((t) => !t.isCompleted).toList();
            final completedTasks = tasks.where((t) => t.isCompleted).toList();
            
            // Sort pending tasks by deadline
            pendingTasks.sort((a, b) {
              if (a.dueDateTime == null && b.dueDateTime == null) return 0;
              if (a.dueDateTime == null) return 1;
              if (b.dueDateTime == null) return -1;
              return a.dueDateTime!.compareTo(b.dueDateTime!);
            });

            // Sort completed tasks by completion date (newest first) or update time
            completedTasks.sort((a, b) {
              // Assuming completedAt is set, otherwise fallback to updatedAt
              final aTime = a.completedAt ?? a.updatedAt;
              final bTime = b.completedAt ?? b.updatedAt;
              return bTime.compareTo(aTime);
            });
            
            return TabBarView(
              children: [
                _buildTaskList(context, ref, pendingTasks),
                _buildTaskList(context, ref, completedTasks, isCompletedTab: true),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _showAddTaskDialog(context, ref);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, WidgetRef ref, List<TaskModel> tasks, {bool isCompletedTab = false}) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCompletedTab ? Icons.check_circle_outline : Icons.assignment_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isCompletedTab ? 'No completed tasks yet' : 'No pending tasks! \nGreat job or add new ones.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final highlightColor = !isCompletedTab ? _getDeadlineHighlightColor(task.dueDateTime) : null;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: highlightColor,
          child: ListTile(
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task.description != null) Text(task.description!),
                if (task.dueDateTime != null)
                  Text(
                    'Due: ${_formatDeadline(task.dueDateTime!, hasTime: task.hasDueTime)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: highlightColor != null ? Colors.white : Colors.grey[700],
                    ),
                  ),
                if (task.tags.isNotEmpty)
                  Wrap(
                    spacing: 4,
                    children: task.tags.map((tag) {
                      return Chip(
                        label: Text(
                          tag.name,
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: Color(tag.colorValue).withOpacity(0.2),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      );
                    }).toList(),
                  ),
              ],
            ),
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (value) async {
                await ref.read(taskListProvider.notifier).toggleTask(task.id!, value ?? false);
                
                if (value == true) {
                   // 1. Award XP regardless of context
                   final result = await GamificationHelper.processTaskCompletion(ref, task);
                   
                   // 2. Show feedback only if still mounted
                   if (context.mounted && result.hasAnyFeedback) {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        barrierColor: Colors.black.withOpacity(0.5),
                        builder: (context) => GamificationResultWidget(
                          result: result,
                          onComplete: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      );
                   }
                }
              },
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                ref.read(taskListProvider.notifier).deleteTask(task.id!);
              },
            ),
            onTap: () {
              _showEditTaskDialog(context, ref, task);
            },
          ),
        ).animate().fade().slideX(); 
      },
    );
  }

  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    final tagsAsync = ref.read(tagListProvider);
    List<TagModel> selectedTags = [];
    DateTime? selectedReminder;
    DateTime? selectedDueDate;
    TimeOfDay? selectedDueTime;
    String? recurrenceInterval; // null, 'daily', 'weekly', 'custom'
    List<int> recurrenceCustomDays = [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('New Task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(hintText: 'Task Title'),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  const Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  tagsAsync.when(
                    data: (tags) {
                      if (tags.isEmpty) return const Text('No tags available.');
                      return Wrap(
                        spacing: 8,
                        children: tags.map((tag) {
                          final isSelected = selectedTags.contains(tag);
                          return FilterChip(
                            label: Text(tag.name),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  selectedTags.add(tag);
                                } else {
                                  selectedTags.remove(tag);
                                }
                              });
                            },
                            backgroundColor: Color(tag.colorValue).withOpacity(0.1),
                            selectedColor: Color(tag.colorValue).withOpacity(0.4),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const SizedBox(),
                    error: (_, __) => const Text('Error loading tags'),
                  ),
                  const SizedBox(height: 16),
                  
                  // Recurrence Dropdown
                  const Text('Recurrence:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String?>(
                    value: recurrenceInterval,
                    isExpanded: true,
                    items: const [
                       DropdownMenuItem(value: null, child: Text('No Recurrence')),
                       DropdownMenuItem(value: 'daily', child: Text('Daily')),
                       DropdownMenuItem(value: 'custom', child: Text('Weekly (Select Days)')),
                    ], 
                    onChanged: (value) {
                      setState(() {
                        recurrenceInterval = value;
                      });
                    }
                  ),
                  
                  // Custom Days Selector
                  if (recurrenceInterval == 'custom') ...[
                    const SizedBox(height: 8),
                     Wrap(
                      spacing: 4,
                      children: List.generate(7, (index) {
                        final dayIndex = index + 1; // 1 = Mon
                        final isSelected = recurrenceCustomDays.contains(dayIndex);
                        final dayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];
                        return FilterChip(
                          label: Text(dayName, style: const TextStyle(fontSize: 10)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                recurrenceCustomDays.add(dayIndex);
                              } else {
                                recurrenceCustomDays.remove(dayIndex);
                              }
                            });
                          },
                          visualDensity: VisualDensity.compact,
                        );
                      }),
                    ),
                  ],

                  const SizedBox(height: 16),
                  const Divider(),
                  
                  // Due Date & Time Logic
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedDueDate == null 
                              ? 'No Due Date' 
                              : 'Due: ${selectedDueDate!.toString().substring(0, 10)}${selectedDueTime != null ? " at ${selectedDueTime!.format(context)}" : ""}',
                        ),
                      ),
                      if (recurrenceInterval != 'daily')
                        IconButton(
                          icon: const Icon(Icons.edit_calendar),
                          tooltip: 'Set Date',
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now().subtract(const Duration(days: 365)), 
                              lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                            );
                            if (date != null) {
                              setState(() {
                                selectedDueDate = date;
                              });
                            }
                          },
                        ),
                      if (selectedDueDate != null || recurrenceInterval == 'daily')
                        IconButton(
                          icon: Icon(Icons.access_time, color: selectedDueTime != null ? Theme.of(context).primaryColor : null),
                          tooltip: 'Set Time',
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (time != null) {
                              setState(() {
                                selectedDueTime = time;
                                // If daily and no date selected, set to today
                                if (recurrenceInterval == 'daily' && selectedDueDate == null) {
                                  selectedDueDate = DateTime.now();
                                }
                              });
                            }
                          },
                        ),
                      if ((selectedDueDate != null && recurrenceInterval != 'daily'))
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() {
                              selectedDueDate = null;
                              selectedDueTime = null;
                            });
                          },
                        ),
                    ],
                  ),

                  // Reminder Logic
                  Row(
                    children: [
                      const Icon(Icons.alarm, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedReminder == null 
                              ? 'No Reminder' 
                              : 'Remind: ${_formatDateTime(selectedReminder!)}',
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_alarm),
                         onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDueDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null && context.mounted) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (time != null) {
                              setState(() {
                                selectedReminder = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        },
                      ),
                      if (selectedReminder != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() {
                              selectedReminder = null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    // Combine Date and Time
                    DateTime? finalDueDate;
                    if (selectedDueDate != null) {
                      finalDueDate = DateTime(
                        selectedDueDate!.year,
                        selectedDueDate!.month,
                        selectedDueDate!.day,
                        selectedDueTime?.hour ?? 0,
                        selectedDueTime?.minute ?? 0,
                      );
                    }

                    ref.read(taskListProvider.notifier).addTask(
                          controller.text,
                          tags: selectedTags,
                          reminderTime: selectedReminder,
                          dueDateTime: finalDueDate,
                          hasDueTime: selectedDueTime != null,
                          recurrenceInterval: recurrenceInterval,
                          recurrenceDays: recurrenceInterval == 'custom' ? recurrenceCustomDays : null,
                        );
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, WidgetRef ref, TaskModel task) {
    final controller = TextEditingController(text: task.title);
    final tagsAsync = ref.read(tagListProvider);
    List<TagModel> selectedTags = [...task.tags];
    DateTime? selectedDueDate = task.dueDateTime;
    TimeOfDay? selectedDueTime = task.hasDueTime && task.dueDateTime != null 
        ? TimeOfDay(hour: task.dueDateTime!.hour, minute: task.dueDateTime!.minute) 
        : null;
    
    // Recurrence state
    String? recurrenceInterval = task.recurrenceInterval;
    List<int> recurrenceCustomDays = [...(task.recurrenceDays ?? [])];

    // Reminder state (just take first for UI simplicity for now, or null)
    DateTime? selectedReminder = task.reminders.isNotEmpty ? task.reminders.first.scheduledAt : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit Task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                 crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(hintText: 'Task Title'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  tagsAsync.when(
                    data: (tags) {
                      if (tags.isEmpty) return const Text('No tags available.');
                      return Wrap(
                        spacing: 8,
                        children: tags.map((tag) {
                          final isSelected = selectedTags.any((t) => t.id == tag.id);
                          return FilterChip(
                            label: Text(tag.name),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  selectedTags.add(tag);
                                } else {
                                  selectedTags.removeWhere((t) => t.id == tag.id);
                                }
                              });
                            },
                            backgroundColor: Color(tag.colorValue).withOpacity(0.1),
                            selectedColor: Color(tag.colorValue).withOpacity(0.4),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const SizedBox(),
                    error: (_, __) => const Text('Error loading tags'),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Recurrence Dropdown
                  const Text('Recurrence:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String?>(
                    value: recurrenceInterval,
                    isExpanded: true,
                    items: const [
                       DropdownMenuItem(value: null, child: Text('No Recurrence')),
                       DropdownMenuItem(value: 'daily', child: Text('Daily')),
                       DropdownMenuItem(value: 'custom', child: Text('Weekly (Select Days)')),
                    ], 
                    onChanged: (value) {
                      setState(() {
                        recurrenceInterval = value;
                      });
                    }
                  ),
                   if (recurrenceInterval == 'custom') ...[
                    const SizedBox(height: 8),
                     Wrap(
                      spacing: 4,
                      children: List.generate(7, (index) {
                        final dayIndex = index + 1; // 1 = Mon
                        final isSelected = recurrenceCustomDays.contains(dayIndex);
                        final dayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];
                        return FilterChip(
                          label: Text(dayName, style: const TextStyle(fontSize: 10)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                recurrenceCustomDays.add(dayIndex);
                              } else {
                                recurrenceCustomDays.remove(dayIndex);
                              }
                            });
                          },
                          visualDensity: VisualDensity.compact,
                        );
                      }),
                    ),
                  ],


                  const SizedBox(height: 16),
                  const Divider(),

                  // Due Date & Time Logic
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedDueDate == null 
                              ? 'No Due Date' 
                              : 'Due: ${selectedDueDate!.toString().substring(0, 10)}${selectedDueTime != null ? " at ${selectedDueTime!.format(context)}" : ""}',
                        ),
                      ),
                      if (recurrenceInterval != 'daily')
                        IconButton(
                          icon: const Icon(Icons.edit_calendar),
                          tooltip: 'Set Date',
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedDueDate ?? DateTime.now(),
                              firstDate: DateTime.now().subtract(const Duration(days: 365)),
                              lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                            );
                            if (date != null) {
                              setState(() {
                                selectedDueDate = date;
                              });
                            }
                          },
                        ),
                      if (selectedDueDate != null || recurrenceInterval == 'daily')
                        IconButton(
                          icon: Icon(Icons.access_time, color: selectedDueTime != null ? Theme.of(context).primaryColor : null),
                          tooltip: 'Set Time',
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: selectedDueTime ?? TimeOfDay.now(),
                            );
                            if (time != null) {
                              setState(() {
                                selectedDueTime = time;
                                if (recurrenceInterval == 'daily' && selectedDueDate == null) {
                                  selectedDueDate = DateTime.now();
                                }
                              });
                            }
                          },
                        ),

                      if (selectedDueDate != null && recurrenceInterval != 'daily')
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() {
                              // Don't clear date for edit if it was set, allow clearing? Yes.
                              selectedDueDate = null;
                              selectedDueTime = null;
                            });
                          },
                        ),
                    ],
                  ),

                  // Reminder Logic
                  Row(
                    children: [
                      const Icon(Icons.alarm, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          selectedReminder == null 
                              ? 'No Reminder' 
                              : 'Remind: ${_formatDateTime(selectedReminder!)}',
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_alarm),
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedReminder ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date != null && context.mounted) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (time != null) {
                              setState(() {
                                selectedReminder = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        },
                      ),
                      if (selectedReminder != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() {
                              selectedReminder = null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    // Combine Date and Time
                    DateTime? finalDueDate;
                    if (selectedDueDate != null) {
                      finalDueDate = DateTime(
                        selectedDueDate!.year,
                        selectedDueDate!.month,
                        selectedDueDate!.day,
                        selectedDueTime?.hour ?? 0,
                        selectedDueTime?.minute ?? 0,
                      );
                    }
                    
                    final reminders = selectedReminder != null 
                        ? [ReminderModel(scheduledAt: selectedReminder!, isTriggered: false)]
                        : <ReminderModel>[];

                    final updatedTask = task.copyWith(
                      title: controller.text,
                      tags: selectedTags,
                      dueDateTime: finalDueDate,
                      hasDueTime: selectedDueTime != null,
                      recurrenceInterval: recurrenceInterval,
                      recurrenceDays: recurrenceInterval == 'custom' ? recurrenceCustomDays : null,
                      reminders: reminders,
                    );
                    ref.read(taskListProvider.notifier).updateTask(updatedTask);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}

String _formatDateTime(DateTime dt) {
  return '${dt.month}/${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
}

// Helper function to get deadline highlight color
Color? _getDeadlineHighlightColor(DateTime? dueDateTime) {
  if (dueDateTime == null) return null;
  
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dueDate = DateTime(dueDateTime.year, dueDateTime.month, dueDateTime.day);
  final daysDifference = dueDate.difference(today).inDays;
  
  if (daysDifference == 0) {
    // Same day - RED
    return Colors.red[400];
  } else if (daysDifference == 1 || daysDifference == 2) {
    // Within 2 days - ORANGE
    return Colors.orange[400];
  }
  
  return null; // No highlight for other tasks
}

// Helper function to format deadline display
String _formatDeadline(DateTime dueDateTime, {bool hasTime = true}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dueDate = DateTime(dueDateTime.year, dueDateTime.month, dueDateTime.day);
  final daysDifference = dueDate.difference(today).inDays;
  
  final timeStr = hasTime 
      ? ' at ${dueDateTime.hour.toString().padLeft(2, '0')}:${dueDateTime.minute.toString().padLeft(2, '0')}'
      : '';

  if (daysDifference == 0) {
    return 'Today$timeStr';
  } else if (daysDifference == 1) {
    return 'Tomorrow$timeStr';
  } else if (daysDifference == 2) {
    return 'In 2 days$timeStr';
  } else if (daysDifference > 0) {
    return '${dueDateTime.month}/${dueDateTime.day}/${dueDateTime.year}$timeStr';
  } else {
    return 'OVERDUE - ${dueDateTime.month}/${dueDateTime.day}/${dueDateTime.year}';
  }
}

