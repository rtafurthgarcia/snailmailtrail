
import 'package:get_it/get_it.dart';
import 'package:snail_mail_trail/domain/services/contact_manager.dart';
import 'package:snail_mail_trail/domain/services/contact_manager_impl.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/services/database_service_impl.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository_impl.dart';
import 'package:watch_it/watch_it.dart';

final GetIt locator = GetIt.instance;

Future<void> setupDependencies() async {
  di.registerSingletonAsync<DatabaseService>(() async {
    final db = DatabaseServiceImpl();
    await db.initStore();
    return db;
  });
  di.registerSingletonWithDependencies<ContactRepository>(() => ContactRepositoryImpl(di.get()), dependsOn: [DatabaseService]);
  di.registerSingletonWithDependencies<ContactManager>(() => ContactManagerImpl(di.get()), dependsOn: [ContactRepository]);
}