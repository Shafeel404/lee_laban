import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../../lib/db_client.dart';
import '../../lib/auth.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405, body: 'Method not allowed');
  }

  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final username = body['username'] as String?;
    final password = body['password'] as String?;

    if (username == null || password == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Username and password are required'},
      );
    }

    final usersColl = await DbClient.instance.getCollection('users');
    
    final user = await usersColl.findOne(where.eq('username', username));
    if (user == null) {
      return Response.json(
        statusCode: 401,
        body: {'error': 'Invalid credentials'},
      );
    }

    final storedHash = user['password'] as String;
    final isPasswordValid = BCrypt.checkpw(password, storedHash);

    if (!isPasswordValid) {
      return Response.json(
        statusCode: 401,
        body: {'error': 'Invalid credentials'},
      );
    }
    
    final userRole = user['role'] as String? ?? 'users';

    // Generate JWT
    final token = Auth.generateToken({
      'id': user['id'],
      'username': username,
      'role': userRole,
    });

    return Response.json(body: {
      'message': 'Login successful',
      'token': token,
      'user': {
        'username': username,
        'role': userRole,
      }
    });
  } catch (e) {
    return Response.json(statusCode: 500, body: {'error': e.toString()});
  }
}
