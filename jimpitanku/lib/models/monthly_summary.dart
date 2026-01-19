import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'monthly_summary.g.dart';

@HiveType(typeId: 2)
class MonthlySummary {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final int year;
  @HiveField(2)
  final int month;
  @HiveField(3)
  final double totalAmount;
  @HiveField(4)
  final int dayCount;
  @HiveField(5)
  final DateTime createdAt;
  @HiveField(6)
  final DateTime lastUpdated;
  @HiveField(7)
  final bool isSynced;

  MonthlySummary({
    required this.id,
    required this.year,
    required this.month,
    required this.totalAmount,
    required this.dayCount,
    required this.createdAt,
    required this.lastUpdated,
    this.isSynced = true,
  });

  factory MonthlySummary.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MonthlySummary(
      id: doc.id,
      year: data['year'] as int,
      month: data['month'] as int,
      totalAmount: (data['totalAmount'] as num).toDouble(),
      dayCount: data['dayCount'] as int,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
      isSynced: data['isSynced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'year': year,
      'month': month,
      'totalAmount': totalAmount,
      'dayCount': dayCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'isSynced': isSynced,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'year': year,
      'month': month,
      'totalAmount': totalAmount,
      'dayCount': dayCount,
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory MonthlySummary.fromJson(Map<String, dynamic> json) {
    return MonthlySummary(
      id: json['id'] as String,
      year: json['year'] as int,
      month: json['month'] as int,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      dayCount: json['dayCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  MonthlySummary copyWith({
    String? id,
    int? year,
    int? month,
    double? totalAmount,
    int? dayCount,
    DateTime? createdAt,
    DateTime? lastUpdated,
    bool? isSynced,
  }) {
    return MonthlySummary(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      totalAmount: totalAmount ?? this.totalAmount,
      dayCount: dayCount ?? this.dayCount,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  MonthlySummary markAsSynced() {
    return copyWith(
      isSynced: true,
      lastUpdated: DateTime.now(),
    );
  }

  MonthlySummary markAsPendingSync() {
    return copyWith(
      isSynced: false,
      lastUpdated: DateTime.now(),
    );
  }

  String get monthName {
    const monthNames = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return monthNames[month - 1];
  }
}
