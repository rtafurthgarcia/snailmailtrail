import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';

import '../../objectbox.g.dart'; // created by `flutter pub run build_runner build`

import 'dart:io' show Platform, Directory, stdout;

class DatabaseServiceImpl implements DatabaseService {
  late final Store? _store;

  Store? get store => _store;

  @override
  Future<Store> initStore() async {
    Directory appsDir;
    stdout.writeln(Platform.operatingSystem);
    if (Platform.isAndroid || Platform.isFuchsia || Platform.isIOS) {
      appsDir = await getApplicationDocumentsDirectory();
    } else {
      appsDir = await getTemporaryDirectory();
    }
    return await openStore(
      directory: p.join(appsDir.path, ".snail_mail_trail"),
    ); // Initializes the ObjectBox database
  }
}
