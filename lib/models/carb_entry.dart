class CarbEntry {
  final String id;
  final double amount;
  final DateTime timestamp;

  CarbEntry({
    required this.id,
    required this.amount,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CarbEntry.fromMap(Map<String, dynamic> map) {
    return CarbEntry(
      id: map['id'],
      amount: map['amount'].toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}