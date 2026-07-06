import 'package:mongo_dart/mongo_dart.dart';
import 'package:dotenv/dotenv.dart';

class DbClient {
  DbClient._privateConstructor();
  static final DbClient instance = DbClient._privateConstructor();

  Db? _db;

  Future<Db> get db async {
    if (_db != null && _db!.isConnected) {
      return _db!;
    }
    await connect();
    return _db!;
  }

  Future<void> connect() async {
    if (_db != null && _db!.isConnected) return;
    
    final env = DotEnv()..load();
    final uri = env['MONGODB_URI'] ?? 'mongodb://127.0.0.1:27017/lee_laban';
    
    try {
      _db = await Db.create(uri);
      await _db!.open();
      print('Connected to MongoDB successfully!');
    } catch (e) {
      print('Failed to connect to MongoDB: $e');
      rethrow;
    }
  }

  Future<DbCollection> getCollection(String name) async {
    final database = await db;
    return database.collection(name);
  }
}
