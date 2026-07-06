import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:mongo_dart/mongo_dart.dart';
void main() async {
  try {
    final db = await Db.create('mongodb://localhost:27017/lee_laban');
  await db.open();
  final usersColl = db.collection('users');
  final newUser = {'id': 'test', 'username': 'testscript', 'role': 'users'};
  await usersColl.insert(newUser);
  final _ = JWT({'id': newUser['id'], 'username': 'testscript', 'role': 'users'})
      .sign(SecretKey('secret')); await db.close(); }
  catch (e, st) { print("ERROR: '"); print(st); } }
