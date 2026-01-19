import 'dart:async';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../models/monthly_summary.dart';
import '../utils/network_utils.dart';
import 'hive_service.dart';
import 'firestore_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();

  factory SyncService() => _instance;

  SyncService._internal();

  final HiveService _hiveService = HiveService();
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> syncToRemote() async {
    // Sync pending income entries
    final pendingEntries = await _hiveService.getPendingSyncIncomeEntries();
    for (final entry in pendingEntries) {
      await _firestoreService.addIncomeEntry(entry);
      await _hiveService.updateIncomeEntry(entry.id, entry.markAsSynced());
    }

    // Sync pending daily summaries
    final pendingDailySummaries =
        await _hiveService.getPendingSyncDailySummaries();
    for (final summary in pendingDailySummaries) {
      await _firestoreService.createDailySummary(summary);
      await _hiveService.updateDailySummary(summary.id, summary.markAsSynced());
    }

    // Sync pending monthly summaries
    final pendingMonthlySummaries =
        await _hiveService.getPendingSyncMonthlySummaries();
    for (final summary in pendingMonthlySummaries) {
      await _firestoreService.createMonthlySummary(summary);
      await _hiveService.updateMonthlySummary(
          summary.id, summary.markAsSynced());
    }

    // Update last sync timestamp
    await _hiveService.setLastSyncTimestamp(DateTime.now());
  }

  Future<void> syncToLocal() async {
    // Fetch all income entries from Firestore
    final remoteEntries = await _firestoreService.getIncomeEntries().first;

    // Save to local storage
    for (final entry in remoteEntries) {
      await _hiveService.saveIncomeEntry(entry);
    }

    // Fetch all daily summaries from Firestore
    final remoteDailySummaries =
        await _firestoreService.getDailySummaries().first;

    // Save to local storage
    for (final summary in remoteDailySummaries) {
      await _hiveService.saveDailySummary(summary);
    }

    // Fetch all monthly summaries from Firestore
    final remoteMonthlySummaries =
        await _firestoreService.getMonthlySummaries().first;

    // Save to local storage
    for (final summary in remoteMonthlySummaries) {
      await _hiveService.saveMonthlySummary(summary);
    }

    // Update last sync timestamp
    await _hiveService.setLastSyncTimestamp(DateTime.now());
  }

  Future<void> handleConflict(
      IncomeEntry localEntry, IncomeEntry remoteEntry) async {
    // Last write wins strategy
    if (remoteEntry.updatedAt.isAfter(localEntry.updatedAt)) {
      // Remote entry is newer, use it
      await _hiveService.updateIncomeEntry(localEntry.id, remoteEntry);
    } else {
      // Local entry is newer, sync to remote
      await _firestoreService.updateIncomeEntry(localEntry.id, localEntry);
      await _hiveService.updateIncomeEntry(
          localEntry.id, localEntry.markAsSynced());
    }
  }

  Stream<ConnectionStatus> get onConnectivityChanged async* {
    yield* NetworkUtils.onConnectivityChanged;
  }

  Future<bool> hasPendingSync() async {
    final pendingEntries = await _hiveService.getPendingSyncIncomeEntries();
    final pendingDailySummaries =
        await _hiveService.getPendingSyncDailySummaries();
    final pendingMonthlySummaries =
        await _hiveService.getPendingSyncMonthlySummaries();

    return pendingEntries.isNotEmpty ||
        pendingDailySummaries.isNotEmpty ||
        pendingMonthlySummaries.isNotEmpty;
  }
}
