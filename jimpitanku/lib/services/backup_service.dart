import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../models/monthly_summary.dart';
import '../models/backup_metadata.dart';
import '../utils/constants.dart';
import 'hive_service.dart';

class BackupService {
  static final BackupService _instance = BackupService._internal();

  factory BackupService() => _instance;

  BackupService._internal();

  final HiveService _hiveService = HiveService();
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd_HH-mm-ss');

  /// Create a backup of all data
  Future<BackupMetadata> createBackup() async {
    final now = DateTime.now();
    final backupId = _dateFormat.format(now);

    // Get all data
    final incomeEntries = await _hiveService.getAllIncomeEntries();
    final dailySummaries = await _hiveService.getAllDailySummaries();
    final monthlySummaries = await _hiveService.getAllMonthlySummaries();

    // Calculate total amount
    final totalAmount = incomeEntries.fold<double>(
      0,
      (sum, entry) => sum + entry.amount,
    );

    // Create backup metadata
    final metadata = BackupMetadata(
      id: backupId,
      createdAt: now,
      entryCount: incomeEntries.length,
      totalAmount: totalAmount,
      version: '1.0.0',
    );

    // Create backup data structure
    final backupData = {
      'metadata': metadata.toJson(),
      'income_entries': incomeEntries.map((e) => e.toJson()).toList(),
      'daily_summaries': dailySummaries.map((s) => s.toJson()).toList(),
      'monthly_summaries': monthlySummaries.map((s) => s.toJson()).toList(),
    };

    // Save to file
    final directory = await getApplicationDocumentsDirectory();
    final backupPath = '${directory.path}/backup_$backupId.json';
    final file = File(backupPath);
    await file.writeAsString(jsonEncode(backupData));

    return metadata;
  }

  /// Restore data from backup
  Future<void> restoreBackup(String backupPath) async {
    final file = File(backupPath);
    final jsonString = await file.readAsString();
    final backupData = jsonDecode(jsonString) as Map<String, dynamic>;

    // Clear existing data
    await _hiveService.clearAll();

    // Restore income entries
    final entriesData = backupData['income_entries'] as List;
    for (final entryData in entriesData) {
      final entry = IncomeEntry.fromJson(entryData as Map<String, dynamic>);
      await _hiveService.saveIncomeEntry(entry);
    }

    // Restore daily summaries
    final dailySummariesData = backupData['daily_summaries'] as List;
    for (final summaryData in dailySummariesData) {
      final summary =
          DailySummary.fromJson(summaryData as Map<String, dynamic>);
      await _hiveService.saveDailySummary(summary);
    }

    // Restore monthly summaries
    final monthlySummariesData = backupData['monthly_summaries'] as List;
    for (final summaryData in monthlySummariesData) {
      final summary =
          MonthlySummary.fromJson(summaryData as Map<String, dynamic>);
      await _hiveService.saveMonthlySummary(summary);
    }
  }

  /// Get backup metadata from backup file
  Future<BackupMetadata?> getBackupMetadata(String backupPath) async {
    try {
      final file = File(backupPath);
      final jsonString = await file.readAsString();
      final backupData = jsonDecode(jsonString) as Map<String, dynamic>;
      final metadataData = backupData['metadata'] as Map<String, dynamic>;
      return BackupMetadata.fromJson(metadataData);
    } catch (e) {
      return null;
    }
  }

  /// Get list of all backup files
  Future<List<BackupMetadata>> getBackupList() async {
    final directory = await getApplicationDocumentsDirectory();
    final files = directory
        .listSync()
        .where((entity) =>
            entity.path.contains('backup_') && entity.path.endsWith('.json'))
        .toList();

    final backups = <BackupMetadata>[];
    for (final file in files) {
      final metadata = await getBackupMetadata(file.path);
      if (metadata != null) {
        backups.add(metadata);
      }
    }

    // Sort by creation date (newest first)
    backups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return backups;
  }

  /// Delete a backup file
  Future<void> deleteBackup(String backupId) async {
    final directory = await getApplicationDocumentsDirectory();
    final backupPath = '${directory.path}/backup_$backupId.json';
    final file = File(backupPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Share a backup file
  Future<void> shareBackup(String backupId) async {
    final directory = await getApplicationDocumentsDirectory();
    final backupPath = '${directory.path}/backup_$backupId.json';
    final file = File(backupPath);

    if (await file.exists()) {
      await Share.shareXFiles(
        [XFile(backupPath)],
        subject: 'JimpitanKu - Backup $backupId',
      );
    }
  }

  /// Get backup file size in human-readable format
  Future<String> getBackupFileSize(String backupId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupPath = '${directory.path}/backup_$backupId.json';
      final file = File(backupPath);
      final bytes = await file.length();

      if (bytes < 1024) {
        return '$bytes B';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(1)} KB';
      } else {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Clean up old backups (keep only the last N backups)
  Future<void> cleanupOldBackups({int keepCount = 5}) async {
    final backups = await getBackupList();
    if (backups.length <= keepCount) return;

    // Delete oldest backups
    for (int i = keepCount; i < backups.length; i++) {
      await deleteBackup(backups[i].id);
    }
  }

  /// Export backup to a specific location
  Future<void> exportBackup(String backupId, String targetPath) async {
    final directory = await getApplicationDocumentsDirectory();
    final sourcePath = '${directory.path}/backup_$backupId.json';
    final sourceFile = File(sourcePath);
    final targetFile = File(targetPath);

    await sourceFile.copy(targetPath);
  }

  /// Import backup from a specific location
  Future<BackupMetadata?> importBackup(String sourcePath) async {
    try {
      // Read and validate the backup file
      final metadata = await getBackupMetadata(sourcePath);
      if (metadata == null) {
        return null;
      }

      // Copy to backup directory
      final directory = await getApplicationDocumentsDirectory();
      final targetPath = '${directory.path}/backup_${metadata.id}.json';
      final sourceFile = File(sourcePath);
      final targetFile = File(targetPath);

      await sourceFile.copy(targetPath);

      return metadata;
    } catch (e) {
      return null;
    }
  }
}
