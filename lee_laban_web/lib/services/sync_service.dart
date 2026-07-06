import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SyncItem {
  final String id;
  final String action; // 'place_order', 'add_stock', 'void_order', 'restore_order', 'update_quantity', 'delete_item'
  final Map<String, dynamic> data;
  final DateTime timestamp;
  String status; // 'Pending', 'Syncing', 'Synced'

  SyncItem({
    required this.id,
    required this.action,
    required this.data,
    required this.timestamp,
    this.status = 'Pending',
  });
}

class SyncService extends ChangeNotifier {
  final List<SyncItem> _queue = [];
  bool _isSyncing = false;

  List<SyncItem> get queue => _queue;
  bool get isSyncing => _isSyncing;

  void addToQueue(String action, Map<String, dynamic> data) {
    final newItem = SyncItem(
      id: 'SYNC-${DateTime.now().millisecondsSinceEpoch}',
      action: action,
      data: data,
      timestamp: DateTime.now(),
    );
    _queue.add(newItem);
    notifyListeners();
  }

  Future<void> processQueue(dynamic cart) async {
    if (_queue.isEmpty || _isSyncing) return;
    _isSyncing = true;
    notifyListeners();

    final client = http.Client();
    const url = 'http://localhost:8089/billing/queue';

    while (_queue.isNotEmpty) {
      final item = _queue.first;
      item.status = 'Syncing';
      notifyListeners();

      try {
        final payload = {
          'action': item.action,
          'data': item.data,
        };
        final headers = {'Content-Type': 'application/json'};
        if (cart.authToken != null) {
          headers['Authorization'] = 'Bearer ${cart.authToken}';
        }

        final response = await client.post(
          Uri.parse(url),
          headers: headers,
          body: jsonEncode(payload),
        );

        if (response.statusCode == 202) {
          debugPrint('Sync successful for: ${item.action}');
          _queue.removeAt(0);
          item.status = 'Synced';
        } else {
          debugPrint('Failed to sync item ${item.id}. Status: ${response.statusCode}');
          break;
        }
      } catch (e) {
        debugPrint('Network error syncing ${item.id}: $e');
        break;
      }
      notifyListeners();
    }

    _isSyncing = false;
    notifyListeners();
  }
}
