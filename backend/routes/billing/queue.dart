import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:backend/message_queue.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405, body: 'Method Not Allowed');
  }

  try {
    final bodyString = await context.request.body();
    final payload = jsonDecode(bodyString) as Map<String, dynamic>;

    final action = payload['action'] as String?;
    if (action == null || action.isEmpty) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing or empty "action" parameter'},
      );
    }

    final data = payload['data'];
    if (data == null || data is! Map<String, dynamic>) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing or invalid "data" object'},
      );
    }

    // Push to message queue for async processing
    MessageQueue.instance.enqueue(payload);

    return Response.json(
      statusCode: 202, // 202 Accepted
      body: {
        'status': 'accepted',
        'message': 'Action $action added to queue',
        'queueLength': MessageQueue.instance.length,
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid request: $e'},
    );
  }
}
