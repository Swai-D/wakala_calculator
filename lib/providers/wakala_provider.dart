import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../db/database_helper.dart';
import '../models/network.dart';
import '../models/daily_entry.dart';

class WakalaProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final _uuid = const Uuid();

  List<NetworkModel> networks = [];
  double capital = 0;
  DailyEntry? latestEntry;
  List<DailyEntry> history = [];
  bool isLoading = true;

  Future<void> loadAll() async {
    isLoading = true;
    notifyListeners();

    networks = await _db.getNetworks();
    capital = await _db.getCapital();
    latestEntry = await _db.getLatestEntry();
    history = await _db.getAllEntries();

    isLoading = false;
    notifyListeners();
  }

  double amountFor(String networkId) {
    if (latestEntry == null) return 0;
    return latestEntry!.amountsByNetworkId[networkId] ?? 0;
  }

  double get totalFloat {
    if (latestEntry == null) return 0;
    return latestEntry!.total;
  }

  double get balance => capital - totalFloat;

  bool get hasEntryToday {
    if (latestEntry == null) return false;
    final now = DateTime.now();
    final d = latestEntry!.date;
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  Future<void> saveDailyEntry(Map<String, double> amountsByNetworkId) async {
    final entry = DailyEntry(
      id: _uuid.v4(),
      date: DateTime.now(),
      amountsByNetworkId: amountsByNetworkId,
      capitalAtEntry: capital,
    );
    await _db.saveEntry(entry);
    await loadAll();
  }

  Future<void> addNetwork(String name, int colorValue, {String iconKey = 'device-mobile'}) async {
    await _db.addNetwork(name: name, iconKey: iconKey, colorValue: colorValue);
    await loadAll();
  }

  Future<void> updateNetwork(NetworkModel network) async {
    await _db.updateNetwork(network);
    await loadAll();
  }

  Future<void> deleteNetwork(String id) async {
    await _db.deleteNetwork(id);
    await loadAll();
  }

  Future<void> setCapital(double value) async {
    await _db.setCapital(value);
    await loadAll();
  }
}
