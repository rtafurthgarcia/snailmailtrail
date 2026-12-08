import 'package:snail_mail_trail/objectbox.g.dart';

abstract class DatabaseService {
  Future<Store> initDatabase();
}