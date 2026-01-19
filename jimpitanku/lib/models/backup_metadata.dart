class BackupMetadata {
  final String id;
  final DateTime createdAt;
  final int entryCount;
  final double totalAmount;
  final String version;

  BackupMetadata({
    required this.id,
    required this.createdAt,
    required this.entryCount,
    required this.totalAmount,
    required this.version,
  });

  factory BackupMetadata.fromJson(Map<String, dynamic> json) {
    return BackupMetadata(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      entryCount: json['entryCount'] as int,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      version: json['version'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'entryCount': entryCount,
      'totalAmount': totalAmount,
      'version': version,
    };
  }

  BackupMetadata copyWith({
    String? id,
    DateTime? createdAt,
    int? entryCount,
    double? totalAmount,
    String? version,
  }) {
    return BackupMetadata(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      entryCount: entryCount ?? this.entryCount,
      totalAmount: totalAmount ?? this.totalAmount,
      version: version ?? this.version,
    );
  }
}
