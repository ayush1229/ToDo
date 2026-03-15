import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task_category.dart';

/// Example widget showing how to add category selector to task form
class TaskCategorySelector extends StatefulWidget {
  final TaskCategory initialCategory;
  final ValueChanged<TaskCategory> onChanged;

  const TaskCategorySelector({
    Key? key,
    this.initialCategory = TaskCategory.personal,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<TaskCategorySelector> createState() => _TaskCategorySelectorState();
}

class _TaskCategorySelectorState extends State<TaskCategorySelector> {
  late TaskCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TaskCategory>(
      value: _selectedCategory,
      decoration: InputDecoration(
        labelText: 'Category',
        prefixIcon: const Icon(Icons.category),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: TaskCategory.values.map((category) {
        return DropdownMenuItem(
          value: category,
          child: Row(
            children: [
              Text(
                category.icon,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 12),
              Text(category.displayName),
            ],
          ),
        );
      }).toList(),
      onChanged: (TaskCategory? newValue) {
        if (newValue != null) {
          setState(() {
            _selectedCategory = newValue;
          });
          widget.onChanged(newValue);
        }
      },
      validator: (value) {
        if (value == null) {
          return 'Please select a category';
        }
        return null;
      },
    );
  }
}

/// Alternative: Chip-based category selector
class TaskCategoryChips extends StatefulWidget {
  final TaskCategory initialCategory;
  final ValueChanged<TaskCategory> onChanged;

  const TaskCategoryChips({
    Key? key,
    this.initialCategory = TaskCategory.personal,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<TaskCategoryChips> createState() => _TaskCategoryChipsState();
}

class _TaskCategoryChipsState extends State<TaskCategoryChips> {
  late TaskCategory _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TaskCategory.values.map((category) {
            final isSelected = _selectedCategory == category;
            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(category.icon),
                  const SizedBox(width: 6),
                  Text(category.displayName),
                ],
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = category;
                  });
                  widget.onChanged(category);
                }
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
