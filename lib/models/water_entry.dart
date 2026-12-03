// lib/models/water_entry.dart
class WaterEntry {
  final String id;
  final int amountMl;
  final DateTime timestamp;

  const WaterEntry({
    required this.id,
    required this.amountMl,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount_ml': amountMl,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory WaterEntry.fromMap(Map<String, dynamic> map) {
    return WaterEntry(
      id: map['id'] as String,
      amountMl: map['amount_ml'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  WaterEntry copyWith({
    String? id,
    int? amountMl,
    DateTime? timestamp,
  }) {
    return WaterEntry(
      id: id ?? this.id,
      amountMl: amountMl ?? this.amountMl,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterEntry && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'WaterEntry(id: $id, amountMl: $amountMl, timestamp: $timestamp)';
}
