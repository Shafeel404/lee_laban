import 'package:backend/auth.dart';
import 'package:backend/db_client.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mongo_dart/mongo_dart.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405, body: 'Method not allowed');
  }

  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final username = body['username'] as String?;
    final password = body['password'] as String?;
    final email = body['email'] as String?;

    if (username == null || password == null || email == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Username, password, and email are required'},
      );
    }

    if (password.length < 8) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Password must be at least 8 characters long'},
      );
    }

    final usersColl = await DbClient.instance.getCollection('users');
    
    // Check if user already exists
    final existingUser = await usersColl.findOne(where.eq('username', username));
    if (existingUser != null) {
      return Response.json(
        statusCode: 409,
        body: {'error': 'Username already exists'},
      );
    }

    // Hash password
    final hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());

    // Save to DB
    final newUser = <String, dynamic>{
      'id': 'USER-${DateTime.now().millisecondsSinceEpoch}',
      'username': username,
      'email': email,
      'password': hashedPassword,
      'role': 'users',
      'createdAt': DateTime.now().toIso8601String(),
    };
    
    await usersColl.insert(newUser);

    // Generate JWT
    final token = Auth.generateToken({
      'id': newUser['id'],
      'username': username,
      'role': 'users',
    });

    return Response.json(body: {
      'message': 'User registered successfully',
      'token': token,
      'user': {
        'username': username,
        'role': 'users',
      }
    });
  } catch (e) {
    print('ERROR IN SIGNUP: $e');
    return Response.json(statusCode: 500, body: {'error': 'An internal server error occurred'});
  }
}
