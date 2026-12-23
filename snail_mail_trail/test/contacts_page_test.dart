import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager_impl.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager_impl.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/main.dart';
import 'package:watch_it/watch_it.dart';

class MockContactRepository extends Mock implements ContactsRepository {}

void main() {
  late MockContactRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(Contact());
  });

  setUp(() async {
    mockRepository = MockContactRepository();

    when(() => mockRepository.getContacts()).thenAnswer(
      (_) async => List<Contact>.of([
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
    );
    when(() => mockRepository.saveContactWithAddresses(any())).thenAnswer(
      (_) async => 1,
    );
    when(() => mockRepository.getContact(any())).thenAnswer(
      (invocation) async =>
          Contact()..id = invocation.positionalArguments.first as int,
    );

    await di.reset(); // TODO: replace by scope!
    di.registerSingleton<RouteObserver>(RouteObserver<PageRoute>());
    di.registerSingleton<ContactsRepository>(mockRepository);
    di.registerSingleton<ContactsPageManager>(
      ContactsPageManagerImpl(di<ContactsRepository>()),
    );
    di.registerCachedFactory<ContactPageManager>(
      () => ContactPageManagerImpl(di<ContactsRepository>()),
    );
  });

  Future<void> pumpMainApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: const MainApp()));
    await tester.pumpAndSettle();
  }

  Future<void> openNewContactPage(WidgetTester tester) async {
    await pumpMainApp(tester);
    await tester.tap(find.byKey(const Key('NVContacts')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add a new contact'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    "Test whether the contacts are displayed correctly on the contacts page",
    (tester) async {
      await pumpMainApp(tester);

      await tester.tap(find.byKey(const Key('NVContacts')));
      await tester.ensureVisible(find.byKey(const Key('NVContacts')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('c2')).hitTestable(), findsOneWidget);
      expect(find.bySubtype<Card>(), findsNWidgets(3));
    },
  );

  testWidgets(
    "Test adding a contact",
    (tester) async {
      await openNewContactPage(tester);

      await tester.enterText(
        find.byKey(const Key('contact_firstName')),
        'John',
      );
      await tester.enterText(
        find.byKey(const Key('contact_lastName')),
        'Brown',
      );
      await tester.tap(find.byKey(const Key('contact_save')));
      await tester.pumpAndSettle();

      final saved = verify(
        () => mockRepository.saveContactWithAddresses(captureAny()),
      ).captured;
      final contact = saved.single as Contact;
      expect(contact.firstName, 'John');
      expect(contact.lastName, 'Brown');
    },
  );

  testWidgets(
    "Test adding an address to a contact",
    (tester) async {
      await openNewContactPage(tester);

      expect(find.byKey(const Key('address_label')), findsNothing);

      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('address_label')), findsOneWidget);
      expect(find.byKey(const Key('address_street')), findsOneWidget);
      expect(di<ContactPageManager>().addresses, hasLength(1));
    },
  );

  testWidgets(
    "Test that only a single address per contact can have the same label",
    (tester) async {
      await openNewContactPage(tester);

      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('address_label')), findsNWidgets(2));
      // A new address has no label, so it is reported as required.
      expect(find.text('Label is required'), findsNWidgets(2));

      // Expand the first panel and give it a label.
      await tester.tap(find.byIcon(Icons.expand_more).at(0));
      await tester.pumpAndSettle();

      final firstLabel = find.byKey(const Key('address_label')).at(0);
      await tester.enterText(firstLabel, 'Home');
      await tester.pumpAndSettle();

      // Expand the second panel and reuse the first label: duplicate.
      await tester.tap(find.byIcon(Icons.expand_more).at(1));
      await tester.pumpAndSettle();

      final secondLabel = find.byKey(const Key('address_label')).at(1);
      final secondLabelError = find.descendant(
        of: secondLabel,
        matching: find.text('Labels must be unique'),
      );

      await tester.enterText(secondLabel, 'Home');
      await tester.pumpAndSettle();
      expect(secondLabelError, findsOneWidget);

      // A unique label clears the duplicate error on that address.
      await tester.enterText(secondLabel, 'Work');
      await tester.pumpAndSettle();
      expect(secondLabelError, findsNothing);
    },
  );

  testWidgets(
    "Test that only a single address can be the preferred one per contact",
    (tester) async {
      await openNewContactPage(tester);

      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();

      // No address is preferred by default.
      expect(find.text('Preferred'), findsNothing);

      // Expand the second panel and mark its address as preferred.
      await tester.tap(find.byIcon(Icons.expand_more).at(1));
      await tester.pumpAndSettle();

      final secondPreferred = find.byKey(const Key('address_preferred')).at(1);
      await tester.tap(secondPreferred);
      await tester.pumpAndSettle();

      expect(find.text('Preferred'), findsOneWidget);

      final addresses = di<ContactPageManager>().addresses;
      expect(
        di<ContactPageManager>().preferredAddress.value,
        same(addresses[1]),
      );
    },
  );

  testWidgets(
    "Test that popup menu items reveal and clear the optional address fields",
    (tester) async {
      await openNewContactPage(tester);

      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();

      // Optional fields start hidden.
      expect(
        find.byKey(const Key('address_subAdministrativeArea')),
        findsNothing,
      );
      expect(find.byKey(const Key('address_subLocality')), findsNothing);
      expect(find.byKey(const Key('address_poBox')), findsNothing);
      expect(find.byKey(const Key('address_neighborhood')), findsNothing);

      await tester.tap(find.byKey(const Key('address_addFieldMenu')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add a po box'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('address_poBox')), findsOneWidget);

      // The new field can be cleared again, which hides it.
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('address_poBox')),
          matching: find.byIcon(Icons.close),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('address_poBox')), findsNothing);

      // Leave the contact page so the widget-scoped get_it scope is dropped
      // during the test rather than during teardown.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    },
  );
}
