import 'package:dart_frog/dart_frog.dart';
import 'package:backend/db_client.dart';
import 'package:backend/seed_products.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405, body: 'Method Not Allowed');
  }

  try {
    final productsColl = await DbClient.instance.getCollection('products');
    var products = await productsColl.find().toList();

    if (products.isEmpty) {
      print('Seeding database with default products...');
      final mutableSeedProducts = seedProducts.map((p) => Map<String, dynamic>.from(p)).toList();
      await productsColl.insertAll(mutableSeedProducts);
      products = await productsColl.find().toList();
    }

    final cleanProducts = products.map((p) {
      final map = Map<String, dynamic>.from(p);
      map.remove('_id');
      return map;
    }).toList();

    return Response.json(body: cleanProducts);
  } catch (e, stack) {
    print('Error in GET /products: $e');
    print(stack);
    return Response.json(
      statusCode: 500,
      body: {'error': 'Database error: $e'},
    );
  }
}
