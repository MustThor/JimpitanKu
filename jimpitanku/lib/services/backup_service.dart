import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../models/monthly_summary.dart';
import '../models/backup_metadata.dart';
import '../utils/constants.dart';
import 'firestore_service.dart';

class BackupService {
  static final BackupService _instance = BackupService._internal();

  factory BackupService() => _instance;

  BackupService._internal();

  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd_HH-mm-ss');

  /// Create a backup of all data
  Future<BackupMetadata> createBackup() async {
    print('[DEBUG BACKUP] Starting backup creation...');
    final now = DateTime.now();
    final backupId = _dateFormat.format(now);
    print('[DEBUG BACKUP] Backup ID: $backupId');

    // Get all data from Firestore
    print('[DEBUG BACKUP] Reading data from FIRESTORE (cloud database)...');

    // Get income entries from Firestore
    final incomeEntriesSnapshot = await _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isDeleted', isEqualTo: false)
        .get();
    final incomeEntries = incomeEntriesSnapshot.docs
        .map((doc) => IncomeEntry.fromFirestore(doc))
        .toList();
    print(
        '[DEBUG BACKUP] Found ${incomeEntries.length} income entries in Firestore');

    // DIAGNOSTIC: Check isSynced status before backup
    final syncedCount = incomeEntries.where((e) => e.isSynced).length;
    final notSyncedCount = incomeEntries.where((e) => !e.isSynced).length;
    print('[DEBUG BACKUP] BEFORE BACKUP - isSynced status:');
    print('[DEBUG BACKUP]   - Synced: $syncedCount entries');
    print('[DEBUG BACKUP]   - Not synced: $notSyncedCount entries');

    // Get daily summaries from Firestore
    final dailySummariesSnapshot = await _firestore
        .collection(AppConstants.dailySummariesCollection)
        .get();
    final dailySummaries = dailySummariesSnapshot.docs
        .map((doc) => DailySummary.fromFirestore(doc))
        .toList();
    print(
        '[DEBUG BACKUP] Found ${dailySummaries.length} daily summaries in Firestore');

    // Get monthly summaries from Firestore
    final monthlySummariesSnapshot = await _firestore
        .collection(AppConstants.monthlySummariesCollection)
        .get();
    final monthlySummaries = monthlySummariesSnapshot.docs
        .map((doc) => MonthlySummary.fromFirestore(doc))
        .toList();
    print(
        '[DEBUG BACKUP] Found ${monthlySummaries.length} monthly summaries in Firestore');

    print('[DEBUG BACKUP] Successfully read all data from Firestore!');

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
    print('[DEBUG BACKUP] Backup file created at: $backupPath');

    // FIX: Update isSynced field to true for all income entries after backup
    print(
        '[DEBUG BACKUP] Updating isSynced field to true for all income entries...');
    try {
      final batch = _firestore.batch();
      for (final doc in incomeEntriesSnapshot.docs) {
        batch.update(doc.reference,
            {'isSynced': true, 'updatedAt': Timestamp.fromDate(now)});
      }
      print('[DEBUG BACKUP] Committing batch update...');
      await batch.commit().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('[DEBUG BACKUP] ⏱️ TIMEOUT: Batch update took too long (>10s)');
          throw TimeoutException('Batch update timeout');
        },
      );
      print(
          '[DEBUG BACKUP] ✓ Updated ${incomeEntriesSnapshot.docs.length} income entries to isSynced=true');
    } catch (e, stackTrace) {
      print('[DEBUG BACKUP] ❌ ERROR during batch update: $e');
      print('[DEBUG BACKUP] Stack trace: $stackTrace');
      print(
          '[DEBUG BACKUP] ⚠️ WARNING: Continuing despite update failure. Backup file was created successfully.');
      // DO NOT rethrow - allow backup to complete successfully even if sync fails
      // The backup file has been created, so we consider the operation successful
    }

    // DIAGNOSTIC: Check isSynced status after backup
    print('[DEBUG BACKUP] Checking isSynced status AFTER backup creation...');
    try {
      final incomeEntriesAfterBackup = await _firestore
          .collection(AppConstants.incomeEntriesCollection)
          .where('isDeleted', isEqualTo: false)
          .get()
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print(
              '[DEBUG BACKUP] ⏱️ TIMEOUT: Diagnostic query took too long (>10s)');
          throw TimeoutException('Diagnostic query timeout');
        },
      );
      final incomeEntriesAfter = incomeEntriesAfterBackup.docs
          .map((doc) => IncomeEntry.fromFirestore(doc))
          .toList();

      final syncedCountAfter =
          incomeEntriesAfter.where((e) => e.isSynced).length;
      final notSyncedCountAfter =
          incomeEntriesAfter.where((e) => !e.isSynced).length;
      print('[DEBUG BACKUP] AFTER BACKUP - isSynced status:');
      print('[DEBUG BACKUP]   - Synced: $syncedCountAfter entries');
      print('[DEBUG BACKUP]   - Not synced: $notSyncedCountAfter entries');

      if (syncedCountAfter == incomeEntriesAfter.length) {
        print(
            '[DEBUG BACKUP] ✓ SUCCESS: All entries are now synced! The backup icon should now show green.');
      } else {
        print('[DEBUG BACKUP] ⚠️ WARNING: Not all entries are synced yet.');
      }
    } catch (e, stackTrace) {
      print('[DEBUG BACKUP] ❌ ERROR during diagnostic check: $e');
      print('[DEBUG BACKUP] Stack trace: $stackTrace');
      print(
          '[DEBUG BACKUP] ⚠️ WARNING: Continuing despite diagnostic failure.');
      // DO NOT rethrow - allow backup to complete successfully
    }

    return metadata;
  }

  /// Restore data from backup
  Future<void> restoreBackup(String backupPath) async {
    print('[DEBUG RESTORE] Starting restore from: $backupPath');

    final file = File(backupPath);
    final jsonString = await file.readAsString();
    final backupData = jsonDecode(jsonString) as Map<String, dynamic>;

    print('[DEBUG RESTORE] Parsing backup data...');
    final entriesData = backupData['income_entries'] as List;
    final dailySummariesData = backupData['daily_summaries'] as List;
    final monthlySummariesData = backupData['monthly_summaries'] as List;

    print('[DEBUG RESTORE] Backup contains:');
    print('[DEBUG RESTORE] - ${entriesData.length} income entries');
    print('[DEBUG RESTORE] - ${dailySummariesData.length} daily summaries');
    print('[DEBUG RESTORE] - ${monthlySummariesData.length} monthly summaries');

    // Clear existing data from Firestore
    print('[DEBUG RESTORE] Clearing existing Firestore data...');

    // Delete all income entries
    final existingIncomeEntries =
        await _firestore.collection(AppConstants.incomeEntriesCollection).get();
    for (final doc in existingIncomeEntries.docs) {
      await doc.reference.delete();
    }
    print(
        '[DEBUG RESTORE] Deleted ${existingIncomeEntries.docs.length} existing income entries from Firestore');

    // Delete all daily summaries
    final existingDailySummaries = await _firestore
        .collection(AppConstants.dailySummariesCollection)
        .get();
    for (final doc in existingDailySummaries.docs) {
      await doc.reference.delete();
    }
    print(
        '[DEBUG RESTORE] Deleted ${existingDailySummaries.docs.length} existing daily summaries from Firestore');

    // Delete all monthly summaries
    final existingMonthlySummaries = await _firestore
        .collection(AppConstants.monthlySummariesCollection)
        .get();
    for (final doc in existingMonthlySummaries.docs) {
      await doc.reference.delete();
    }
    print(
        '[DEBUG RESTORE] Deleted ${existingMonthlySummaries.docs.length} existing monthly summaries from Firestore');

    // Restore income entries to Firestore
    print('[DEBUG RESTORE] Restoring income entries to FIRESTORE...');
    for (final entryData in entriesData) {
      final entry = IncomeEntry.fromJson(entryData as Map<String, dynamic>);
      await _firestore
          .collection(AppConstants.incomeEntriesCollection)
          .add(entry.toFirestore());
    }
    print(
        '[DEBUG RESTORE] Restored ${entriesData.length} income entries to Firestore');

    // Restore daily summaries to Firestore
    print('[DEBUG RESTORE] Restoring daily summaries to FIRESTORE...');
    for (final summaryData in dailySummariesData) {
      final summary =
          DailySummary.fromJson(summaryData as Map<String, dynamic>);
      await _firestore
          .collection(AppConstants.dailySummariesCollection)
          .doc(summary.id)
          .set(summary.toFirestore());
    }
    print(
        '[DEBUG RESTORE] Restored ${dailySummariesData.length} daily summaries to Firestore');

    // Restore monthly summaries to Firestore
    print('[DEBUG RESTORE] Restoring monthly summaries to FIRESTORE...');
    for (final summaryData in monthlySummariesData) {
      final summary =
          MonthlySummary.fromJson(summaryData as Map<String, dynamic>);
      await _firestore
          .collection(AppConstants.monthlySummariesCollection)
          .doc(summary.id)
          .set(summary.toFirestore());
    }
    print(
        '[DEBUG RESTORE] Restored ${monthlySummariesData.length} monthly summaries to Firestore');

    print('[DEBUG RESTORE] Successfully restored all data to FIRESTORE!');
    print('[DEBUG RESTORE] The UI will now display the restored data.');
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
