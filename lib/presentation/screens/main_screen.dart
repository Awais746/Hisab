import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'transaction_list_screen.dart';
import 'wallet_screen.dart';
import 'budget_screen.dart';
import 'settings_screen.dart';
import 'add_transaction_screen.dart';
import 'analytics_screen.dart';
import '../../core/utils/responsive_utils.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const TransactionListScreen(),
    const AnalyticsScreen(),
    const WalletScreen(),
    const BudgetScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, size: 24.w),
            selectedIcon: Icon(Icons.dashboard, size: 24.w),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined, size: 24.w),
            selectedIcon: Icon(Icons.list_alt, size: 24.w),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined, size: 24.w),
            selectedIcon: Icon(Icons.analytics, size: 24.w),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined, size: 24.w),
            selectedIcon: Icon(Icons.account_balance_wallet, size: 24.w),
            label: 'Wallets',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline, size: 24.w),
            selectedIcon: Icon(Icons.pie_chart, size: 24.w),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined, size: 24.w),
            selectedIcon: Icon(Icons.settings, size: 24.w),
            label: 'Settings',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              heroTag: 'home_add_fab',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddTransactionScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
