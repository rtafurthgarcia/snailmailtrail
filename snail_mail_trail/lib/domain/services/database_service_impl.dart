import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';

import '../../objectbox.g.dart'; // created by `flutter pub run build_runner build`

import 'dart:io' show Directory;

class DatabaseServiceImpl implements DatabaseService {
  late final Store? _store;

  @override
  Store? get store => _store;

  @override
  Future<void> initStore({bool isTest = true}) async {
    Directory appsDir;

    appsDir = await getApplicationDocumentsDirectory();
    
    if (kDebugMode || isTest) {
      _store = Store(getObjectBoxModel(), directory: "memory:test-db");
    } else {
      _store = await openStore(
        directory: p.join(appsDir.path, "Snail Mail Trail"),
      ); // Initializes the ObjectBox database
    }
  }
}
