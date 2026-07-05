import 'package:flutter/material.dart';

class IconHelper {
  static const Map<String, IconData> _icons = {
    'device-mobile': Icons.smartphone_outlined,
    'cash': Icons.payments_outlined,
    'clock': Icons.schedule_outlined,
    'bank': Icons.account_balance_outlined,
    'wallet': Icons.account_balance_wallet_outlined,
    'card': Icons.credit_card_outlined,
  };

  static IconData iconFor(String key) {
    return _icons[key] ?? Icons.smartphone_outlined;
  }

  static List<MapEntry<String, IconData>> get allOptions => _icons.entries.toList();

  static const List<int> colorOptions = [
    0xFF16A34A,
    0xFF2563EB,
    0xFFDC2626,
    0xFFEA580C,
    0xFF0F766E,
    0xFFCA8A04,
    0xFF7C3AED,
    0xFFDB2777,
  ];
}
