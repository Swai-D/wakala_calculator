import 'dart:convert';

class DailyEntry {
  final String id;
  final DateTime date;
  final Map<String, double> amountsByNetworkId;
  final double capitalAtEntry;

  DailyEntry({
    required this.id,
    required this.date,
    required this.amountsByNetworkId,
    required this.capitalAtEntry,
  });

  double get total =>
      amountsByNetworkId.values.fold(0.0, (sum, v) => sum + v);

  double get balance => capitalAtEntry - total;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'amounts_json': jsonEncode(amountsByNetworkId),
      'capital_at_entry': capitalAtEntry,
    };
  }

  factory DailyEntry.fromMap(Map<String, dynamic> map) {
    final decoded = jsonDecode(map['amounts_json'] as String) as Map;
    final amounts = decoded.map(
      (key, value) => MapEntry(key as String, (value as num).toDouble()),
    );
    return DailyEntry(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      amountsByNetworkId: amounts,
      capitalAtEntry: (map['capital_at_entry'] as num).toDouble(),
    );
  }
}
