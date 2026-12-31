import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/checklist_item.dart';

/// Shared reactive store for ReadyBox emergency checklist items and progress tracking.
class ChecklistStore extends ChangeNotifier {
  ChecklistStore._();

  static final ChecklistStore instance = ChecklistStore._();
  static const String itemsStorageKey = 'readybox_checklist_items';

  List<ChecklistItem> _items = List<ChecklistItem>.from(ChecklistItem.defaults);
  List<ChecklistItem> get items => List.unmodifiable(_items);

  int get totalCount => _items.length;
  int get packedCount => _items.where((item) => item.isPacked).length;
  int get pendingCount => totalCount - packedCount;
  double get progress => totalCount == 0 ? 0.0 : packedCount / totalCount;
  int get percent => (progress * 100).round();

  ({int packed, int total, double progress, int percent}) categoryStats(
    String category,
  ) {
    final matching = _items.where((item) => item.category == category).toList();
    final total = matching.length;
    final packed = matching.where((item) => item.isPacked).length;
    final ratio = total == 0 ? 0.0 : packed / total;
    return (
      packed: packed,
      total: total,
      progress: ratio,
      percent: (ratio * 100).round(),
    );
  }

  Future<void> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(itemsStorageKey);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw) as List<dynamic>;
    _items = decoded
        .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((item) => item.toJson()).toList());
    await prefs.setString(itemsStorageKey, encoded);
  }

  Future<void> toggleItem(String id, bool isPacked) async {
    _items = _items
        .map((item) => item.id == id ? item.copyWith(isPacked: isPacked) : item)
        .toList();
    notifyListeners();
    await _saveItems();
  }

  Future<void> addItem({
    required String title,
    required String category,
  }) async {
    final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';
    _items = [
      ChecklistItem(id: id, title: title, category: category),
      ..._items,
    ];
    notifyListeners();
    await _saveItems();
  }

  Future<void> updateItem({
    required String id,
    required String title,
    required String category,
  }) async {
    _items = _items
        .map(
          (item) => item.id == id
              ? item.copyWith(title: title, category: category)
              : item,
        )
        .toList();
    notifyListeners();
    await _saveItems();
  }

  Future<void> deleteItem(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    notifyListeners();
    await _saveItems();
  }

  void resetForTesting() {
    _items = List<ChecklistItem>.from(ChecklistItem.defaults);
    notifyListeners();
  }
}
