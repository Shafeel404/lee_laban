import 'package:dart_frog/dart_frog.dart';
import 'package:backend/db_client.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405, body: 'Method Not Allowed');
  }

  try {
    final ordersColl = await DbClient.instance.getCollection('orders');
    final stockColl = await DbClient.instance.getCollection('stock_transactions');
    final settingsColl = await DbClient.instance.getCollection('settings');

    final orders = await ordersColl.find().toList();
    final stock = await stockColl.find().toList();
    final settingsDoc = await settingsColl.findOne();

    // Clean up _id fields
    final cleanOrders = orders.map((o) {
      final map = Map<String, dynamic>.from(o);
      map.remove('_id');
      return map;
    }).toList();

    final cleanStock = stock.map((s) {
      final map = Map<String, dynamic>.from(s);
      map.remove('_id');
      return map;
    }).toList();

    final cleanSettings = settingsDoc != null ? Map<String, dynamic>.from(settingsDoc) : null;
    if (cleanSettings != null) {
      cleanSettings.remove('_id');
    }

    return Response.json(
      body: {
        'orders': cleanOrders,
        'stockTransactions': cleanStock,
        'settings': cleanSettings,
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Database error: $e'},
    );
  }
}
