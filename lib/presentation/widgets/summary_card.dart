import 'package:flutter/material.dart';
import '../../core/utils/responsive_utils.dart';

class SummaryCard extends StatelessWidget {
  final double income;
  final double expense;
  final double balance;

  const SummaryCard({
    super.key,
    required this.income,
    required this.expense,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color:
            Theme.of(context).cardTheme.color ?? Theme.of(context).primaryColor,
        borderRadius: BorderRadius.circular(12.w),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.tealAccent.withValues(alpha: 0.6),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 0),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Text(
              'Total Balance',
              style: TextStyle(color: Colors.white70, fontSize: 14.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              'RS ${balance.toStringAsFixed(0)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryItem(
                  context,
                  icon: Icons.arrow_downward,
                  label: 'Income',
                  amount: income,
                  color: Colors.greenAccent,
                ),
                _buildSummaryItem(
                  context,
                  icon: Icons.arrow_upward,
                  label: 'Expense',
                  amount: expense,
                  color: Colors.redAccent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required double amount,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20.w,
          backgroundColor: Colors.white24,
          child: Icon(icon, color: color, size: 20.w),
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
            ),
            Text(
              'RS ${amount.toStringAsFixed(0)}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
