class GlucoseReading {
  final String id;
  final double value;
  final DateTime timestamp;

  GlucoseReading({
    required this.id,
    required this.value,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'value': value,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory GlucoseReading.fromMap(Map<String, dynamic> map) {
    return GlucoseReading(
      id: map['id'],
      value: map['value'].toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}