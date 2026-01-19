class AppConstants {
  // Collection Names
  static const String incomeEntriesCollection = 'income_entries';
  static const String dailySummariesCollection = 'daily_summaries';
  static const String monthlySummariesCollection = 'monthly_summaries';

  // Hive Box Names
  static const String incomeEntriesBox = 'income_entries';
  static const String dailySummariesBox = 'daily_summaries';
  static const String monthlySummariesBox = 'monthly_summaries';
  static const String syncStatusBox = 'sync_status';
  static const String appSettingsBox = 'app_settings';

  // App Info
  static const String appName = 'JimpitanKu';
  static const String appVersion = '1.0.0';

  // Quick Add Amounts
  static const List<int> quickAddAmounts = [1000, 2000, 5000, 10000];

  // Date Format
  static const String dateFormat = 'dd MMMM yyyy';
  static const String timeFormat = 'HH:mm';

  // Currency
  static const String currencySymbol = 'Rp';
  static const String locale = 'id_ID';

  // Backup
  static const String backupExtension = '.json';
  static const int defaultBackupRetentionDays = 30;

  // End Day
  static const int endDayHour = 0; // Midnight
  static const int endDayMinute = 0;

  // Sync
  static const Duration syncRetryDelay = Duration(seconds: 5);
  static const int maxSyncRetries = 3;
}
