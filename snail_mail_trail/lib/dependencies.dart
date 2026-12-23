import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager_impl.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/services/database_service_impl.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository_impl.dart';
import 'package:watch_it/watch_it.dart';

final GetIt locator = GetIt.instance;

Future<void> registerDependencies() async {
  di.registerSingleton<RouteObserver>(RouteObserver<PageRoute>());
  di.registerSingletonAsync<DatabaseService>(() async {
    final db = DatabaseServiceImpl();
    await db.initStore(isTest: false);
    return db;
  });
  di.registerSingletonWithDependencies<ContactsRepository>(() {
    final repo = ContactsRepositoryImpl(di.get());
    if (kDebugMode) {
      repo.seedContacts(60);
    }
    return repo;
  }, dependsOn: [DatabaseService]);
  di.registerSingletonWithDependencies<ContactsPageManager>(
    () => ContactsPageManagerImpl(di.get()),
    dependsOn: [ContactsRepository],
  );
}
