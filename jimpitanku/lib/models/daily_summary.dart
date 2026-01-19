import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'daily_summary.g.dart';

@HiveType(typeId: 1)
class DailySummary {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final DateTime date;
  @HiveField(2)
  final double totalAmount;
  @HiveField(3)
  final int entryCount;
  @HiveField(4)
  final DateTime createdAt;
  @HiveField(5)
  final DateTime? archivedAt;
  @HiveField(6)
  final bool isSynced;

  DailySummary({
    required this.id,
    required this.date,
    required this.totalAmount,
    required this.entryCount,
    required this.createdAt,
    this.archivedAt,
    this.isSynced = true,
  });

  factory DailySummary.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailySummary(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
      entryCount: data['entryCount'] as int,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      archivedAt: data['archivedAt'] != null
          ? (data['archivedAt'] as Timestamp).toDate()
          : null,
      isSynced: data['isSynced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'totalAmount': totalAmount,
      'entryCount': entryCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'archivedAt': archivedAt != null ? Timestamp.fromDate(archivedAt!) : null,
      'isSynced': isSynced,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'totalAmount': totalAmount,
      'entryCount': entryCount,
      'createdAt': createdAt.toIso8601String(),
      'archivedAt': archivedAt?.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory DailySummary.fromJson(Map<String, dynamic> json) {
    return DailySummary(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      entryCount: json['entryCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      archivedAt: json['archivedAt'] != null
          ? DateTime.parse(json['archivedAt'] as String)
          : null,
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  DailySummary copyWith({
    String? id,
    DateTime? date,
    double? totalAmount,
    int? entryCount,
    DateTime? createdAt,
    DateTime? archivedAt,
    bool? isSynced,
  }) {
    return DailySummary(
      id: id ?? this.id,
      date: date ?? this.date,
      totalAmount: totalAmount ?? this.totalAmount,
      entryCount: entryCount ?? this.entryCount,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  DailySummary markAsArchived() {
    return copyWith(
      archivedAt: DateTime.now(),
      isSynced: false,
    );
  }

  DailySummary markAsSynced() {
    return copyWith(
      isSynced: true,
    );
  }

  DailySummary markAsPendingSync() {
    return copyWith(
      isSynced: false,
    );
  }
}
