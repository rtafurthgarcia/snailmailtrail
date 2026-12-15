import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager_impl.dart';
import 'package:snail_mail_trail/main.dart';
import 'package:watch_it/watch_it.dart';

class MockContactRepository extends Mock implements ContactsRepository {}

void main() {
  testWidgets(
    "Test whether the contacts are displayed correctly on the contacts page",
    (tester) async {
      // Arrange
      final mockRepository = MockContactRepository();
      // when getContacts() get called, will run the stub
      when(() => mockRepository.getContacts()).thenAnswer(
        (_) => Future.value(
          List<Contact>.of([
            Contact()
              ..firstName = "Frederick"
              ..id = 4
              ..lastName = "Engels"
              ..dateOfBirth = DateTime.now(),
            Contact()
              ..firstName = "Karl"
              ..id = 3
              ..lastName = "Marx"
              ..dateOfBirth = DateTime.now(),
            Contact()
              ..firstName = "Rosa"
              ..id = 2
              ..lastName = "Luxemburg"
              ..dateOfBirth = DateTime.now()
              ..isMe = true,
          ]),
        ),
      );

      di.registerSingleton<ContactsRepository>(
        mockRepository,
      ); // Shadow with mock
      di.registerSingleton<ContactsManager>(
        ContactsManagerImpl(di.get<ContactsRepository>())
      );

      // Act
      await tester.pumpWidget(const MainApp());
      await tester.tap(find.byKey(Key("NVContacts")));
      await tester.ensureVisible(find.byKey(Key("NVContacts")));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byKey(Key("c2")).hitTestable(), findsOne);
      expect(find.bySubtype<Card>(), findsNWidgets(3));
    },
  );

  tearDown(() {
    //di.popScope();
  });
}
