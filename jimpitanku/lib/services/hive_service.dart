import 'package:hive_flutter/hive_flutter.dart';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../models/monthly_summary.dart';
import '../utils/constants.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();

  factory HiveService() => _instance;

  HiveService._internal();

  late Box _incomeEntriesBox;
  late Box _dailySummariesBox;
  late Box _monthlySummariesBox;
  late Box _syncStatusBox;
  late Box _appSettingsBox;

  Future<void> init() async {
    await Hive.openBox(AppConstants.incomeEntriesBox);
    await Hive.openBox(AppConstants.dailySummariesBox);
    await Hive.openBox(AppConstants.monthlySummariesBox);
    await Hive.openBox(AppConstants.syncStatusBox);
    await Hive.openBox(AppConstants.appSettingsBox);

    _incomeEntriesBox = Hive.box(AppConstants.incomeEntriesBox);
    _dailySummariesBox = Hive.box(AppConstants.dailySummariesBox);
    _monthlySummariesBox = Hive.box(AppConstants.monthlySummariesBox);
    _syncStatusBox = Hive.box(AppConstants.syncStatusBox);
    _appSettingsBox = Hive.box(AppConstants.appSettingsBox);
  }

  // Income Entries
  Future<void> saveIncomeEntry(IncomeEntry entry) async {
    await _incomeEntriesBox.put(entry.id, entry);
  }

  Future<void> updateIncomeEntry(String id, IncomeEntry entry) async {
    await _incomeEntriesBox.put(id, entry);
  }

  Future<void> deleteIncomeEntry(String id) async {
    await _incomeEntriesBox.delete(id);
  }

  Future<IncomeEntry?> getIncomeEntry(String id) async {
    return _incomeEntriesBox.get(id);
  }

  Future<List<IncomeEntry>> getAllIncomeEntries() async {
    final entries = _incomeEntriesBox.values.toList().cast<IncomeEntry>();
    return entries.where((entry) => !entry.isDeleted).toList();
  }

  Future<List<IncomeEntry>> getIncomeEntriesByDate(DateTime date) async {
    final entries = await getAllIncomeEntries();
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return entries
        .where((entry) =>
            !entry.isArchived &&
            entry.date
                .isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
            entry.date.isBefore(endOfDay))
        .toList();
  }

  // Daily Summaries
  Future<void> saveDailySummary(DailySummary summary) async {
    await _dailySummariesBox.put(summary.id, summary);
  }

  Future<void> updateDailySummary(String id, DailySummary summary) async {
    await _dailySummariesBox.put(id, summary);
  }

  Future<DailySummary?> getDailySummary(String id) async {
    return _dailySummariesBox.get(id);
  }

  Future<List<DailySummary>> getAllDailySummaries() async {
    return _dailySummariesBox.values.toList().cast<DailySummary>();
  }

  // Monthly Summaries
  Future<void> saveMonthlySummary(MonthlySummary summary) async {
    await _monthlySummariesBox.put(summary.id, summary);
  }

  Future<void> updateMonthlySummary(String id, MonthlySummary summary) async {
    await _monthlySummariesBox.put(id, summary);
  }

  Future<MonthlySummary?> getMonthlySummary(String id) async {
    return _monthlySummariesBox.get(id);
  }

  Future<List<MonthlySummary>> getAllMonthlySummaries() async {
    return _monthlySummariesBox.values.toList().cast<MonthlySummary>();
  }

  // Sync Status
  Future<void> setLastSyncTimestamp(DateTime timestamp) async {
    await _syncStatusBox.put('last_sync_timestamp', timestamp);
  }

  Future<DateTime?> getLastSyncTimestamp() async {
    return _syncStatusBox.get('last_sync_timestamp');
  }

  // App Settings
  Future<void> setThemeMode(String mode) async {
    await _appSettingsBox.put('theme_mode', mode);
  }

  Future<String?> getThemeMode() async {
    return _appSettingsBox.get('theme_mode');
  }

  // Clear Data
  Future<void> clearAll() async {
    await _incomeEntriesBox.clear();
    await _dailySummariesBox.clear();
    await _monthlySummariesBox.clear();
  }

  // Pending Sync Items
  Future<List<IncomeEntry>> getPendingSyncIncomeEntries() async {
    final entries = await getAllIncomeEntries();
    return entries.where((entry) => !entry.isSynced).toList();
  }

  Future<List<DailySummary>> getPendingSyncDailySummaries() async {
    final summaries = await getAllDailySummaries();
    return summaries.where((summary) => !summary.isSynced).toList();
  }

  Future<List<MonthlySummary>> getPendingSyncMonthlySummaries() async {
    final summaries = await getAllMonthlySummaries();
    return summaries.where((summary) => !summary.isSynced).toList();
  }
}
