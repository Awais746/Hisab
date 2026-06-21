import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../widgets/charts/expense_pie_chart.dart';
import '../../domain/entities/category.dart';
import 'package:intl/intl.dart';
import '../../core/utils/responsive_utils.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  String _selectedFilter = '7 Days'; // 'Today', '7 Days', '30 Days'

  @override
  Widget build(BuildContext context) {
    final transactionState = ref.watch(transactionNotifierProvider);
    final categoryState = ref.watch(categoryNotifierProvider);

    // Filter Transactions
    final now = DateTime.now();
    DateTime startDate;

    if (_selectedFilter == 'Today') {
      startDate = DateTime(now.year, now.month, now.day);
    } else if (_selectedFilter == '7 Days') {
      startDate = now.subtract(const Duration(days: 6)); // Include today
      startDate = DateTime(startDate.year, startDate.month, startDate.day);
    } else {
      startDate = now.subtract(const Duration(days: 29));
      startDate = DateTime(startDate.year, startDate.month, startDate.day);
    }

    final filteredTransactions = transactionState.transactions.where((t) {
      if (t.type != 'Expense') return false;
      return t.date.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(now.add(const Duration(days: 1)));
    }).toList();

    // Prepare data for Pie Chart
    final expenseMap = <CategoryEntity, double>{};

    for (var t in filteredTransactions) {
      final category = categoryState.categories.firstWhere(
        (c) => c.id == t.categoryId,
        orElse: () => const CategoryEntity(
          id: -1,
          name: 'Unknown',
          icon: '',
          color: '0xFF9E9E9E',
          type: 'Expense',
          isActive: false,
        ),
      );

      if (expenseMap.containsKey(category)) {
        expenseMap[category] = expenseMap[category]! + t.amount;
      } else {
        expenseMap[category] = t.amount;
      }
    }

    // Weekly/Daily spending data for Bar Chart
    int daysCount = _selectedFilter == 'Today'
        ? 1
        : _selectedFilter == '7 Days'
        ? 7
        : 30;

    final List<Map<CategoryEntity, double>> chartDataByCategory = List.generate(
      daysCount,
      (_) => {},
    );
    final List<String> chartLabels = [];

    for (int i = 0; i < daysCount; i++) {
      final day = _selectedFilter == 'Today'
          ? now
          : now.subtract(Duration(days: (daysCount - 1) - i));

      chartLabels.add(
        _selectedFilter == 'Today' ? 'Today' : DateFormat('d').format(day),
      ); // Show Day number for compactness

      for (var t in filteredTransactions) {
        if (t.date.year == day.year &&
            t.date.month == day.month &&
            t.date.day == day.day) {
          final category = categoryState.categories.firstWhere(
            (c) => c.id == t.categoryId,
            orElse: () => const CategoryEntity(
              id: -1,
              name: 'Other',
              icon: '',
              color: '0xFF9E9E9E',
              type: 'Expense',
              isActive: false,
            ),
          );

          chartDataByCategory[i].update(
            category,
            (value) => value + t.amount,
            ifAbsent: () => t.amount,
          );
        }
      }
    }

    // Calculate MaxY
    double maxY = 0;
    for (var dayMap in chartDataByCategory) {
      double dayTotal = dayMap.values.fold(0, (sum, item) => sum + item);
      if (dayTotal > maxY) maxY = dayTotal;
    }
    maxY = maxY > 0 ? maxY * 1.2 : 100;

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // Filter Toggle
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Today', label: Text('Today')),
                    ButtonSegment(value: '7 Days', label: Text('7 Days')),
                    ButtonSegment(value: '30 Days', label: Text('30 Days')),
                  ],
                  selected: {_selectedFilter},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() {
                      _selectedFilter = newSelection.first;
                    });
                  },
                ),
                const SizedBox(height: 24),

                Text(
                  'Expenses by Category',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                if (expenseMap.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('No expenses for this period'),
                  )
                else
                  Card(
                    elevation: 3,
                    margin: EdgeInsets.symmetric(vertical: 8.h),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: ExpensePieChart(data: expenseMap),
                    ),
                  ),

                SizedBox(height: 24.h),
                Text(
                  'Trend ($_selectedFilter)',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),
                Card(
                  elevation: 3,
                  margin: EdgeInsets.symmetric(vertical: 8.h),
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: AspectRatio(
                      aspectRatio: Responsive.isLargeScreen ? 2.5 : 1.6,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxY,
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipItem:
                                  (group, groupIndex, rod, rodIndex) {
                                    return BarTooltipItem(
                                      chartLabels[group.x],
                                      const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30, // Reserve space for titles
                                getTitlesWidget: (double value, TitleMeta meta) {
                                  if (value.toInt() < chartLabels.length) {
                                    // For 30 days, skip some labels to avoid crowding
                                    if (_selectedFilter == '30 Days' &&
                                        value.toInt() % 5 != 0) {
                                      return const Text('');
                                    }
                                    return Text(
                                      chartLabels[value.toInt()],
                                      style: TextStyle(fontSize: 10.sp),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: chartDataByCategory.asMap().entries.map((
                            e,
                          ) {
                            final dayIndex = e.key;
                            final categoryData = e.value;

                            final List<BarChartRodStackItem> stackItems = [];
                            double currentY = 0;

                            categoryData.forEach((category, amount) {
                              if (amount > 0) {
                                final color = Color(
                                  int.tryParse(category.color) ?? 0xFF9E9E9E,
                                );
                                stackItems.add(
                                  BarChartRodStackItem(
                                    currentY,
                                    currentY + amount,
                                    color,
                                  ),
                                );
                                currentY += amount;
                              }
                            });

                            return BarChartGroupData(
                              x: dayIndex,
                              barRods: [
                                BarChartRodData(
                                  toY: currentY,
                                  width: _selectedFilter == '30 Days' ? 8 : 16,
                                  borderRadius: BorderRadius.circular(4),
                                  rodStackItems: stackItems,
                                  color: Colors.transparent,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
