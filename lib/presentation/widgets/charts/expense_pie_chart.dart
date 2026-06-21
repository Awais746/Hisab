import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../domain/entities/category.dart';
import '../../../../core/utils/responsive_utils.dart';

class ExpensePieChart extends StatelessWidget {
  final Map<CategoryEntity, double> data;

  const ExpensePieChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const Center(child: Text('No expense data'));

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.3,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: data.entries.map((entry) {
                final category = entry.key;
                final amount = entry.value;
                final color = Color(int.parse(category.color));

                return PieChartSectionData(
                  color: color,
                  value: amount,
                  title: 'RS ${amount.toStringAsFixed(0)}',
                  radius: 50.w,
                  titleStyle: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        SizedBox(height: 16.h),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: data.entries.map((entry) {
            final category = entry.key;
            final color = Color(int.parse(category.color));

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 16.w,
                  height: 16.w,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4.w),
                  ),
                ),
                SizedBox(width: 6.w),
                Text(category.name, style: TextStyle(fontSize: 12.sp)),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
