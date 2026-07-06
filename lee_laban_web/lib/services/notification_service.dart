import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AppNotification {
  final String id;
  final String message;
  final String orderId;
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.message,
    required this.orderId,
    required this.createdAt,
    this.isRead = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      message: json['message'] ?? '',
      orderId: json['orderId'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      isRead: json['read'] ?? false,
    );
  }
}

class NotificationService extends ChangeNotifier {
  Timer? _pollingTimer;
  String? _authToken;
  DateTime _lastFetchTime = DateTime.now().subtract(const Duration(minutes: 5));
  
  final List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;

  // Callback to show UI alert when a new notification arrives
  Function(AppNotification)? onNewNotification;

  void startPolling(String token) {
    _authToken = token;
    _lastFetchTime = DateTime.now(); // Start fetching from now
    _fetchNotifications(); // initial fetch
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchNotifications();
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _authToken = null;
    _notifications.clear();
    notifyListeners();
  }

  Future<void> _fetchNotifications() async {
    if (_authToken == null) return;
    
    try {
      final url = 'http://localhost:8089/billing/notifications?since=${_lastFetchTime.toUtc().toIso8601String()}';
      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'Bearer $_authToken'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['notifications'] as List;
        
        if (list.isNotEmpty) {
          // Update last fetch time to the newest notification's time
          _lastFetchTime = DateTime.now();

          bool hasNew = false;
          for (var item in list.reversed) { // Process oldest to newest
            final notif = AppNotification.fromJson(item);
            // Check if we already have it
            if (!_notifications.any((n) => n.id == notif.id)) {
              _notifications.insert(0, notif);
              hasNew = true;
              if (onNewNotification != null) {
                onNewNotification!(notif);
              }
            }
          }

          if (hasNew) {
            notifyListeners();
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
    }
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }
}
