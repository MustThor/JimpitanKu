import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

part 'income_entry.g.dart';

@HiveType(typeId: 0)
class IncomeEntry {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final double amount;
  @HiveField(2)
  final DateTime date;
  @HiveField(3)
  final String? description;
  @HiveField(4)
  final DateTime createdAt;
  @HiveField(5)
  final DateTime updatedAt;
  @HiveField(6)
  final bool isArchived;
  @HiveField(7)
  final bool isSynced;
  @HiveField(8)
  final bool isDeleted;

  IncomeEntry({
    required this.id,
    required this.amount,
    required this.date,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.isArchived = false,
    this.isSynced = true,
    this.isDeleted = false,
  });

  factory IncomeEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return IncomeEntry(
      id: doc.id,
      amount: (data['amount'] as num).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      description: data['description'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isArchived: data['isArchived'] as bool? ?? false,
      isSynced: data['isSynced'] as bool? ?? true,
      isDeleted: data['isDeleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isArchived': isArchived,
      'isSynced': isSynced,
      'isDeleted': isDeleted,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isArchived': isArchived,
      'isSynced': isSynced,
      'isDeleted': isDeleted,
    };
  }

  factory IncomeEntry.fromJson(Map<String, dynamic> json) {
    return IncomeEntry(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isArchived: json['isArchived'] as bool? ?? false,
      isSynced: json['isSynced'] as bool? ?? true,
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }

  IncomeEntry copyWith({
    String? id,
    double? amount,
    DateTime? date,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isArchived,
    bool? isSynced,
    bool? isDeleted,
  }) {
    return IncomeEntry(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
      isSynced: isSynced ?? this.isSynced,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  IncomeEntry markAsArchived() {
    return copyWith(
      isArchived: true,
      updatedAt: DateTime.now(),
    );
  }

  IncomeEntry markAsDeleted() {
    return copyWith(
      isDeleted: true,
      updatedAt: DateTime.now(),
    );
  }

  IncomeEntry markAsSynced() {
    return copyWith(
      isSynced: true,
      updatedAt: DateTime.now(),
    );
  }

  IncomeEntry markAsPendingSync() {
    return copyWith(
      isSynced: false,
      updatedAt: DateTime.now(),
    );
  }
}
