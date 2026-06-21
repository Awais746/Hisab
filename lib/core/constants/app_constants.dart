class AppConstants {
  static const String appName = 'Hisab';
  static const String dbName = 'expense_tracker.db';
  static const int dbVersion = 2;

  // Tables
  static const String tableTransaction = 'transactions';
  static const String tableCategory = 'categories';
  static const String tableWallet = 'wallets';
  static const String tableBudget = 'budgets';
  static const String tableUserProfile = 'user_profile';

  // Shared Preferences Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyCurrency = 'currency';
  static const String keyStartWeek = 'start_week';
}
