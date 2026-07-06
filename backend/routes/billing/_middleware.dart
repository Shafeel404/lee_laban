import 'package:dart_frog/dart_frog.dart';
import 'package:backend/auth.dart';

Handler middleware(Handler handler) {
  return (context) async {
    if (context.request.method == HttpMethod.options) {
      return await handler(context);
    }

    final authHeader = context.request.headers['authorization'] ?? context.request.headers['Authorization'];
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return Response.json(
        statusCode: 401,
        body: {'error': 'Unauthorized: Missing or invalid token'},
      );
    }

    final token = authHeader.substring(7);
    final payload = Auth.verifyToken(token);

    if (payload == null) {
      return Response.json(
        statusCode: 401,
        body: {'error': 'Unauthorized: Invalid or expired token'},
      );
    }

    final newContext = context.provide<Map<String, dynamic>>(() => payload);
    return await handler(newContext);
  };
}
