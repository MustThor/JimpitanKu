import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../models/monthly_summary.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Diagnostic method to check Firestore connectivity
  Future<void> testFirestoreConnection() async {
    print('[FIRESTORE DIAGNOSTIC] Testing Firestore connection...');
    try {
      // Test 1: Check if Firebase is initialized
      final apps = Firebase.apps;
      print('[FIRESTORE DIAGNOSTIC] Firebase apps count: ${apps.length}');
      if (apps.isEmpty) {
        print('[FIRESTORE DIAGNOSTIC] ERROR: Firebase is NOT initialized!');
        return;
      }
      print('[FIRESTORE DIAGNOSTIC] Firebase app name: ${apps.first.name}');
      print(
          '[FIRESTORE DIAGNOSTIC] Firebase app project ID: ${apps.first.options.projectId}');

      // Test 2: Try to read from Firestore
      print('[FIRESTORE DIAGNOSTIC] Attempting to read from Firestore...');
      final snapshot = await _firestore
          .collection(AppConstants.incomeEntriesCollection)
          .limit(1)
          .get();
      print('[FIRESTORE DIAGNOSTIC] Successfully read from Firestore!');
      print('[FIRESTORE DIAGNOSTIC] Documents found: ${snapshot.docs.length}');

      // Test 3: Try to write to Firestore
      print('[FIRESTORE DIAGNOSTIC] Attempting to write test document...');
      final testDoc = await _firestore.collection('_diagnostic_test').add({
        'timestamp': FieldValue.serverTimestamp(),
        'test': 'connection_test',
      });
      print(
          '[FIRESTORE DIAGNOSTIC] Successfully wrote test document: ${testDoc.id}');

      // Clean up test document
      await testDoc.delete();
      print('[FIRESTORE DIAGNOSTIC] Successfully deleted test document');
      print(
          '[FIRESTORE DIAGNOSTIC] ✅ ALL TESTS PASSED - Firestore is working correctly!');
    } catch (e, stackTrace) {
      print('[FIRESTORE DIAGNOSTIC] ❌ ERROR: $e');
      print('[FIRESTORE DIAGNOSTIC] Stack trace: $stackTrace');

      // Analyze error type
      if (e.toString().contains('permission-denied') ||
          e.toString().contains('PERMISSION_DENIED')) {
        print('[FIRESTORE DIAGNOSTIC] 🔍 DIAGNOSIS: PERMISSION DENIED');
        print(
            '[FIRESTORE DIAGNOSTIC] → Your Firestore Security Rules are blocking access.');
        print(
            '[FIRESTORE DIAGNOSTIC] → FIX: Update Firestore Security Rules in Firebase Console.');
      } else if (e.toString().contains('not-found') ||
          e.toString().contains('NOT_FOUND')) {
        print('[FIRESTORE DIAGNOSTIC] 🔍 DIAGNOSIS: COLLECTION NOT FOUND');
        print(
            '[FIRESTORE DIAGNOSTIC] → Firestore might not be enabled for your project.');
        print(
            '[FIRESTORE DIAGNOSTIC] → FIX: Enable Firestore Database in Firebase Console.');
      } else if (e.toString().contains('unavailable') ||
          e.toString().contains('network')) {
        print('[FIRESTORE DIAGNOSTIC] 🔍 DIAGNOSIS: NETWORK UNAVAILABLE');
        print('[FIRESTORE DIAGNOSTIC] → Check your internet connection.');
      } else if (e.toString().contains('unauthenticated')) {
        print('[FIRESTORE DIAGNOSTIC] 🔍 DIAGNOSIS: UNAUTHENTICATED');
        print(
            '[FIRESTORE DIAGNOSTIC] → Firebase Authentication might be required.');
      } else {
        print('[FIRESTORE DIAGNOSTIC] 🔍 DIAGNOSIS: UNKNOWN ERROR');
        print(
            '[FIRESTORE DIAGNOSTIC] → Check Firebase Console for more details.');
      }
    }
  }

  // Income Entries
  Future<void> addIncomeEntry(IncomeEntry entry) async {
    print(
        '[DEBUG] FirestoreService.addIncomeEntry: Starting to add entry with ID: ${entry.id}');
    print(
        '[DEBUG] FirestoreService.addIncomeEntry: Entry data: ${entry.toFirestore()}');
    try {
      final docRef = await _firestore
          .collection(AppConstants.incomeEntriesCollection)
          .add(entry.toFirestore());
      print(
          '[DEBUG] FirestoreService.addIncomeEntry: Successfully added entry with Firestore ID: ${docRef.id}');
    } catch (e, stackTrace) {
      print('[ERROR] FirestoreService.addIncomeEntry: Failed to add entry: $e');
      print(
          '[ERROR] FirestoreService.addIncomeEntry: Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> updateIncomeEntry(String id, IncomeEntry entry) async {
    await _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .doc(id)
        .update(entry.toFirestore());
  }

  Future<void> deleteIncomeEntry(String id) async {
    await _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .doc(id)
        .delete();
  }

  Stream<List<IncomeEntry>> getIncomeEntries() {
    return _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isDeleted', isEqualTo: false)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IncomeEntry.fromFirestore(doc))
            .toList());
  }

  Stream<List<IncomeEntry>> getIncomeEntriesByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isDeleted', isEqualTo: false)
        .where('date', isGreaterThanOrEqualTo: startOfDay)
        .where('date', isLessThan: endOfDay)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IncomeEntry.fromFirestore(doc))
            .toList());
  }

  // Daily Summaries
  Future<void> createDailySummary(DailySummary summary) async {
    await _firestore
        .collection(AppConstants.dailySummariesCollection)
        .doc(summary.id)
        .set(summary.toFirestore());
  }

  Future<void> updateDailySummary(String id, DailySummary summary) async {
    await _firestore
        .collection(AppConstants.dailySummariesCollection)
        .doc(id)
        .update(summary.toFirestore());
  }

  Stream<List<DailySummary>> getDailySummaries() {
    return _firestore
        .collection(AppConstants.dailySummariesCollection)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailySummary.fromFirestore(doc))
            .toList());
  }

  // Monthly Summaries
  Future<void> createMonthlySummary(MonthlySummary summary) async {
    await _firestore
        .collection(AppConstants.monthlySummariesCollection)
        .doc(summary.id)
        .set(summary.toFirestore());
  }

  Future<void> updateMonthlySummary(String id, MonthlySummary summary) async {
    await _firestore
        .collection(AppConstants.monthlySummariesCollection)
        .doc(id)
        .update(summary.toFirestore());
  }

  Stream<List<MonthlySummary>> getMonthlySummaries() {
    return _firestore
        .collection(AppConstants.monthlySummariesCollection)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MonthlySummary.fromFirestore(doc))
            .toList());
  }

  // End Day
  Future<void> endDay(DateTime date) async {
    // Get all income entries for the day
    final entries = await _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isArchived', isEqualTo: false)
        .where('isDeleted', isEqualTo: false)
        .where('date',
            isGreaterThanOrEqualTo: DateTime(date.year, date.month, date.day))
        .where('date',
            isLessThan: DateTime(date.year, date.month, date.day + 1))
        .get();

    final incomeEntries =
        entries.docs.map((doc) => IncomeEntry.fromFirestore(doc)).toList();

    if (incomeEntries.isEmpty) return;

    // Calculate total amount
    final totalAmount = incomeEntries.fold<double>(
      0,
      (sum, entry) => sum + entry.amount,
    );

    // Create daily summary
    final summaryId =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final dailySummary = DailySummary(
      id: summaryId,
      date: date,
      totalAmount: totalAmount,
      entryCount: incomeEntries.length,
      createdAt: DateTime.now(),
      isSynced: true,
    );

    await createDailySummary(dailySummary);

    // Archive all entries
    for (final entry in incomeEntries) {
      await updateIncomeEntry(entry.id, entry.markAsArchived());
    }
  }

  // Calculations
  Stream<double> getTotalIncome() {
    return _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isDeleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.fold<double>(
              0,
              (sum, doc) => sum + (doc.data() as Map<String, dynamic>)['amount']
                  as double,
            ));
  }

  Stream<double> getDailyIncome(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isArchived', isEqualTo: false)
        .where('isDeleted', isEqualTo: false)
        .where('date', isGreaterThanOrEqualTo: startOfDay)
        .where('date', isLessThan: endOfDay)
        .snapshots()
        .map((snapshot) => snapshot.docs.fold<double>(
              0,
              (sum, doc) => sum + (doc.data() as Map<String, dynamic>)['amount']
                  as double,
            ));
  }

  Stream<double> getMonthlyIncome(int year, int month) {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth =
        month == 12 ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);

    return _firestore
        .collection(AppConstants.incomeEntriesCollection)
        .where('isArchived', isEqualTo: false)
        .where('isDeleted', isEqualTo: false)
        .where('date', isGreaterThanOrEqualTo: startOfMonth)
        .where('date', isLessThan: endOfMonth)
        .snapshots()
        .map((snapshot) => snapshot.docs.fold<double>(
              0,
              (sum, doc) => sum + (doc.data() as Map<String, dynamic>)['amount']
                  as double,
            ));
  }
}
