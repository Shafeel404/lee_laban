import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dotenv/dotenv.dart';

class Auth {
  static final String _secret = () {
    final env = DotEnv()..load();
    final secret = env['JWT_SECRET'];
    if (secret == null || secret.isEmpty) {
      throw Exception('CRITICAL SECURITY ERROR: JWT_SECRET is not set in the .env file!');
    }
    return secret;
  }();

  static String generateToken(Map<String, dynamic> payload) {
    final jwt = JWT(payload);
    return jwt.sign(SecretKey(_secret), expiresIn: const Duration(days: 7));
  }

  static Map<String, dynamic>? verifyToken(String token) {
    try {
      final jwt = JWT.verify(token, SecretKey(_secret));
      return jwt.payload as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }
}
