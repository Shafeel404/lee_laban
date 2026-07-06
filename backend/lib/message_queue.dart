import 'dart:async';
import 'package:mongo_dart/mongo_dart.dart';
import 'db_client.dart';

class MessageQueue {
  MessageQueue._privateConstructor();
  static final MessageQueue instance = MessageQueue._privateConstructor();

  final List<Map<String, dynamic>> _queue = [];
  bool _isProcessing = false;

  void enqueue(Map<String, dynamic> message) {
    _queue.add(message);
    _processNext();
  }

  int get length => _queue.length;

  Future<void> _processNext() async {
    if (_isProcessing || _queue.isEmpty) return;
    _isProcessing = true;

    final message = _queue.first;
    final action = message['action'] as String?;
    final data = message['data'] as Map<String, dynamic>? ?? {};

    print('Processing MQ message: $action');
    try {
      await _handleMessage(action, data);
      _queue.removeAt(0);
      print('Successfully processed MQ message: $action');
    } catch (e, stack) {
      print('Error processing MQ message $action: $e');
      print(stack);
      // Wait before retrying (simple retry policy: keep in queue and wait 5 seconds)
      await Future<void>.delayed(const Duration(seconds: 5));
    } finally {
      _isProcessing = false;
      // Schedule next message processing
      Timer(Duration.zero, _processNext);
    }
  }

  Future<void> _handleMessage(String? action, Map<String, dynamic> data) async {
    switch (action) {
      case 'place_order':
        final ordersColl = await DbClient.instance.getCollection('orders');
        if (!data.containsKey('id') || !data.containsKey('total')) {
          throw Exception('Invalid order payload');
        }
        // Sanitize NoSQL injection by ensuring keys don't start with '$'
        final sanitizedData = data.map((k, v) => MapEntry(k.startsWith('\$') ? k.substring(1) : k, v));
        await ordersColl.insert(sanitizedData);

        // Add notification for admins
        final notificationsColl = await DbClient.instance.getCollection('notifications');
        await notificationsColl.insert({
          'id': 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
          'message': 'New order received from ${sanitizedData['customerName'] ?? 'Customer'}',
          'orderId': sanitizedData['id'],
          'targetRole': 'admin',
          'createdAt': DateTime.now().toIso8601String(),
          'read': false,
        });
        break;

      case 'update_order_status':
        final id = data['id'] as String;
        final status = data['status'] as String;
        final ordersColl = await DbClient.instance.getCollection('orders');
        await ordersColl.update(
          where.eq('id', id),
          modify.set('status', status),
        );
        break;

      case 'assign_order':
        final orderId = data['orderId'] as String;
        final deliveryBoyUsername = data['deliveryBoyUsername'] as String;
        final ordersColl2 = await DbClient.instance.getCollection('orders');
        await ordersColl2.update(
          where.eq('id', orderId),
          modify.set('deliveryBoyUsername', deliveryBoyUsername).set('status', 'Assigned'),
        );

        final notificationsColl2 = await DbClient.instance.getCollection('notifications');
        await notificationsColl2.insert({
          'id': 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
          'message': 'You have been assigned order #$orderId',
          'orderId': orderId,
          'targetUserId': deliveryBoyUsername, // using username as ID for simplicity
          'createdAt': DateTime.now().toIso8601String(),
          'read': false,
        });
        break;

      case 'update_stock':
        final category = data['category'] as String;
        final quantity = data['quantity'] as int;
        final stockColl = await DbClient.instance.getCollection('stock_transactions');
        await stockColl.insert({
          'id': data['id'] ?? 'STOCK-${DateTime.now().millisecondsSinceEpoch}',
          'category': category,
          'quantity': quantity,
          'timestamp': DateTime.now().toIso8601String(),
        });
        break;

      case 'add_product':
        final productsColl = await DbClient.instance.getCollection('products');
        if (!data.containsKey('id') || !data.containsKey('name')) {
          throw Exception('Invalid product payload');
        }
        final sanitizedData = data.map((k, v) => MapEntry(k.startsWith('\$') ? k.substring(1) : k, v));
        await productsColl.insert(sanitizedData);
        break;

      case 'delete_product':
        final id = data['id'] as String;
        final productsColl = await DbClient.instance.getCollection('products');
        await productsColl.remove(where.eq('id', id));
        break;

      case 'save_settings':
        final settingsColl = await DbClient.instance.getCollection('settings');
        final existing = await settingsColl.findOne();
        if (existing != null) {
          // Remove _id from data if it's there so we don't try to update the immutable _id field
          data.remove('_id');
          await settingsColl.update(
            where.eq('_id', existing['_id']),
            modify.set('themeMode', data['themeMode'] ?? 'system')
                  .set('isStoreOpen', data['isStoreOpen'] ?? true)
                  .set('minimumOrderValue', data['minimumOrderValue'] ?? 0.0)
                  .set('deliveryFeeSurcharge', data['deliveryFeeSurcharge'] ?? 0.0)
                  .set('freeDeliveryEnabled', data['freeDeliveryEnabled'] ?? false)
                  .set('freeDeliveryThreshold', data['freeDeliveryThreshold'] ?? 250.0),
          );
        } else {
          await settingsColl.insert(data);
        }
        break;

      default:
        print('Unknown action: $action');
    }
  }
}
