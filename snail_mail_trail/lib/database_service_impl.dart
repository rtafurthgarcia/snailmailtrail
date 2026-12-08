import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:snail_mail_trail/database_service.dart';
import 'objectbox.g.dart'; // created by `flutter pub run build_runner build`

class DatabaseServiceImpl extends DatabaseService {
  static final DatabaseServiceImpl _instance = DatabaseServiceImpl._internal();
  late final Store? _store;

  DatabaseServiceImpl._internal();

  factory DatabaseServiceImpl() => _instance;

  Future<Store> get database async {
    if (_store != null) return _store;
    _store = await initDatabase();
    return _store!;
  }

  @override
  Future<Store> initDatabase() async {
    final appsDir = await getApplicationDocumentsDirectory();
    return openStore(directory: p.join(appsDir.path, ".snail_mail_trail")); // Initializes the ObjectBox database
  }

}