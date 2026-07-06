import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../../lib/db_client.dart';
import '../../lib/auth.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405, body: 'Method Not Allowed');
  }

  try {
    // 1. Authenticate user and get role
    final authHeader = context.request.headers['authorization'];
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return Response.json(statusCode: 401, body: {'error': 'Unauthorized'});
    }

    final token = authHeader.substring(7);
    final decoded = Auth.verifyToken(token);
    if (decoded == null) {
      return Response.json(statusCode: 401, body: {'error': 'Invalid token'});
    }

    final userRole = decoded['role'] as String;
    if (userRole != 'admin' && userRole != 'billing') {
      return Response.json(statusCode: 403, body: {'error': 'Forbidden'});
    }

    final usersColl = await DbClient.instance.getCollection('users');
    
    // Fetch users with role = 'delivery_boy'
    final deliveryBoys = await usersColl.find(where.eq('role', 'delivery_boy')).toList();
    
    // Clean up MongoDB _id and remove password
    final result = deliveryBoys.map((u) {
      return {
        'username': u['username'],
        'role': u['role'],
      };
    }).toList();

    return Response.json(body: {'deliveryBoys': result});
  } catch (e) {
    return Response.json(statusCode: 500, body: {'error': e.toString()});
  }
}
