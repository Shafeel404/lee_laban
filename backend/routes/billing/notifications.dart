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
    // 1. Authenticate user and get role/username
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
    final username = decoded['username'] as String;

    // 2. Parse 'since' query parameter
    final sinceStr = context.request.url.queryParameters['since'];
    DateTime? sinceTime;
    if (sinceStr != null) {
      sinceTime = DateTime.tryParse(sinceStr);
    }

    final notificationsColl = await DbClient.instance.getCollection('notifications');
    
    // 3. Build query based on role
    final queryBuilder = where;
    if (userRole == 'admin' || userRole == 'billing') {
      // Admins and billing staff can see notifications for targetRole: 'admin'
      queryBuilder.eq('targetRole', 'admin');
    } else if (userRole == 'delivery_boy') {
      // Delivery boys see notifications assigned to them
      queryBuilder.eq('targetUserId', username);
    } else {
      return Response.json(body: {'notifications': []});
    }

    if (sinceTime != null) {
      queryBuilder.gte('createdAt', sinceTime.toIso8601String());
    }

    queryBuilder.sortBy('createdAt', descending: true);

    final notifications = await notificationsColl.find(queryBuilder).toList();
    
    // Clean up MongoDB _id
    for (var n in notifications) {
      n.remove('_id');
    }

    return Response.json(body: {'notifications': notifications});
  } catch (e) {
    return Response.json(statusCode: 500, body: {'error': e.toString()});
  }
}
