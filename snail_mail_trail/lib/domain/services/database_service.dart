import 'package:snail_mail_trail/objectbox.g.dart';

abstract class DatabaseService {  
  Store? get store; 

  Future<Store> initStore();
}