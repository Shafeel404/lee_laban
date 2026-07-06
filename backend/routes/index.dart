import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  return Response.json(
    body: {
      'status': 'online',
      'service': 'Lee Laban Backend API',
      'database': 'MongoDB',
    },
  );
}
