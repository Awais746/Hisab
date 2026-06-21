import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category.dart';
import '../providers/category_provider.dart';
import '../../core/utils/responsive_utils.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  void _showAddEditCategoryDialog(
    BuildContext context,
    WidgetRef ref, {
    CategoryEntity? category,
  }) {
    final nameController = TextEditingController(text: category?.name ?? '');
    // Simple color picker mock
    final colors = [
      '0xFFF44336', // Red
      '0xFF4CAF50', // Green
      '0xFF2196F3', // Blue
      '0xFFFFEB3B', // Yellow
      '0xFF9C27B0', // Purple
      '0xFFFF9800', // Orange
      '0xFF009688', // Teal
      '0xFFE91E63', // Pink
      '0xFF3F51B5', // Indigo
      '0xFF00BCD4', // Cyan
      '0xFFFFC107', // Amber
      '0xFF8BC34A', // Light Green
      '0xFF795548', // Brown
      '0xFF607D8B', // Blue Grey
      '0xFFFF5722', // Deep Orange
      '0xFFCDDC39', // Lime
    ];
    String selectedColor = category?.color ?? colors[0];
    String selectedIcon = category?.icon ?? 'category';
    String selectedType = category?.type ?? 'Expense';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(category == null ? 'Add Category' : 'Edit Category'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Category Name',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      items: ['Expense', 'Income']
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => selectedType = val!),
                      decoration: const InputDecoration(labelText: 'Type'),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: colors
                            .map(
                              (c) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.0,
                                ),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => selectedColor = c),
                                  child: CircleAvatar(
                                    backgroundColor: Color(int.parse(c)),
                                    child: selectedColor == c
                                        ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    // Icon picker to be added
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      if (category == null) {
                        final newCategory = CategoryEntity(
                          name: nameController.text,
                          icon: selectedIcon,
                          color: selectedColor,
                          type: selectedType,
                          isActive: true, // Default
                        );
                        ref
                            .read(categoryNotifierProvider.notifier)
                            .addCategory(newCategory);
                      } else {
                        final updatedCategory = CategoryEntity(
                          id: category.id,
                          name: nameController.text,
                          icon: selectedIcon,
                          color: selectedColor,
                          type: selectedType,
                          isActive: category.isActive,
                        );
                        ref
                            .read(categoryNotifierProvider.notifier)
                            .updateCategory(updatedCategory);
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryState = ref.watch(categoryNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Categories')),
      body: SafeArea(
        child: categoryState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: categoryState.categories.length,
                itemBuilder: (context, index) {
                  final category = categoryState.categories[index];
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 20.w,
                      backgroundColor: Color(
                        int.tryParse(category.color) ?? 0xFF9E9E9E,
                      ),
                      child: Icon(
                        _getIconData(category.icon),
                        color: Colors.white,
                        size: 20.w,
                      ),
                    ),
                    title: Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      category.type,
                      style: TextStyle(fontSize: 14.sp),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, size: 20.w),
                          onPressed: () => _showAddEditCategoryDialog(
                            context,
                            ref,
                            category: category,
                          ),
                        ),
                        Switch(
                          value: category.isActive,
                          onChanged: (val) {
                            // Toggle active status (Requires update use case or similar)
                            final updated = CategoryEntity(
                              id: category.id,
                              name: category.name,
                              icon: category.icon,
                              color: category.color,
                              type: category.type,
                              isActive: val,
                            );
                            ref
                                .read(categoryNotifierProvider.notifier)
                                .updateCategory(updated);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'category_add_fab',
        onPressed: () => _showAddEditCategoryDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'fastfood':
        return Icons.fastfood;
      case 'commute':
        return Icons.commute;
      case 'home':
        return Icons.home;
      case 'lightbulb':
        return Icons.lightbulb;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'movie':
        return Icons.movie;
      case 'attach_money':
        return Icons.attach_money;
      case 'computer':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }
}
