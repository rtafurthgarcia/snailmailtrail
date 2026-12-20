
import 'package:snail_mail_trail/domain/managers/address_widget_manager.dart';
import 'package:snail_mail_trail/domain/managers/address_widget_manager_impl.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager_impl.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager_impl.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/services/database_service_impl.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository_impl.dart';
import 'package:watch_it/watch_it.dart';

final GetIt locator = GetIt.instance;

Future<void> setupDependencies() async {
  di.registerSingletonAsync<DatabaseService>(() async {
    final db = DatabaseServiceImpl();
    await db.initStore();
    return db;
  });
  di.registerSingletonWithDependencies<ContactsRepository>(() => ContactsRepositoryImpl(di.get()), dependsOn: [DatabaseService]);
  di.registerSingletonWithDependencies<ContactsManager>(() => ContactsManagerImpl(di.get()), dependsOn: [ContactsRepository]);
  di.registerCachedFactory<ContactPageManager>(() => ContactPageManagerImpl(di.get()));
  di.registerCachedFactory<AddressWidgetManager>(() => AddressWidgetManagerImpl(di.get()));
}