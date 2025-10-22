class InsulinDose {
  final String id;
  final double amount;
  final DateTime timestamp;

  InsulinDose({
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

  factory InsulinDose.fromMap(Map<String, dynamic> map) {
    return InsulinDose(
      id: map['id'],
      amount: map['amount'].toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}