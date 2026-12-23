import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_l10n;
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
    di.pushNewScope();
    mockRepository = MockContactRepository();

    when(() => mockRepository.searchContacts("", false)).thenAnswer(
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
    di.registerSingleton<RouteObserver>(RouteObserver<PageRoute>());
    di.registerSingleton<ContactsRepository>(mockRepository);
    di.registerSingleton<ContactsPageManager>(
      ContactsPageManagerImpl(di<ContactsRepository>()),
    );
    di.registerCachedFactory<ContactPageManager>(
      () => ContactPageManagerImpl(di<ContactsRepository>()),
    );
  });

  tearDown(() async {
    di.popScope();
  });

  Future<void> pumpMainApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: const MainApp(),
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          // app_bar_search still reads MaterialLocalizations from the
          // deprecated package:flutter/material.dart.
          // ignore: deprecated_member_use
          flutter_l10n.GlobalMaterialLocalizations.delegate,
        ],
      ),
    );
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
    "Test that saving requires a first name, last name, or both",
    (tester) async {
      await openNewContactPage(tester);

      // Saving with neither name entered is rejected.
      await tester.tap(find.byKey(const Key('contact_save')));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a first name, last name, or both'),
        findsWidgets,
      );
      verifyNever(() => mockRepository.saveContactWithAddresses(any()));

      // A first name alone satisfies the validation.
      await tester.enterText(
        find.byKey(const Key('contact_firstName')),
        'John',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('contact_save')));
      await tester.pumpAndSettle();

      final saved = verify(
        () => mockRepository.saveContactWithAddresses(captureAny()),
      ).captured;
      final contact = saved.single as Contact;
      expect(contact.firstName, 'John');
      expect(contact.lastName, isEmpty);
    },
  );

  testWidgets(
    "Test that a last name alone satisfies the name validation",
    (tester) async {
      await openNewContactPage(tester);

      await tester.enterText(
        find.byKey(const Key('contact_lastName')),
        'Brown',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('contact_save')));
      await tester.pumpAndSettle();

      final saved = verify(
        () => mockRepository.saveContactWithAddresses(captureAny()),
      ).captured;
      final contact = saved.single as Contact;
      expect(contact.firstName, isEmpty);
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

      // The form requires a name, so enter one to keep the "Add address"
      // button enabled.
      await tester.enterText(
        find.byKey(const Key('contact_firstName')),
        'John',
      );

      // Add the first address and give it a label. The "Add address" button is
      // disabled while the most recently added address has no label, so each
      // address must be labelled before another one can be added.
      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();
      final firstLabel = find.byKey(const Key('address_label'));
      await tester.ensureVisible(firstLabel);
      await tester.enterText(firstLabel, 'Home');
      await tester.pumpAndSettle();

      // Add a second address and open its panel.
      await tester.ensureVisible(find.text('Add address'));
      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.expand_more).last);
      await tester.pumpAndSettle();

      // Reusing the first label on the second address reports a duplicate.
      final secondLabel = find.byKey(const Key('address_label')).last;
      await tester.ensureVisible(secondLabel);
      await tester.enterText(secondLabel, 'Home');
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: secondLabel,
          matching: find.text('Labels must be unique'),
        ),
        findsOneWidget,
      );

      // A unique label clears the duplicate error on that address.
      await tester.enterText(secondLabel, 'Work');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: secondLabel,
          matching: find.text('Labels must be unique'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    "Test that only a single address can be the preferred one per contact",
    (tester) async {
      await openNewContactPage(tester);

      // The form requires a name, so enter one to keep the "Add address"
      // button enabled.
      await tester.enterText(
        find.byKey(const Key('contact_firstName')),
        'John',
      );

      // Add two addresses, labelling each one so the "Add address" button is
      // re-enabled in between.
      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('address_label')));
      await tester.enterText(find.byKey(const Key('address_label')), 'Home');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Add address'));
      await tester.tap(find.text('Add address'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.expand_more).last);
      await tester.pumpAndSettle();
      final secondLabel = find.byKey(const Key('address_label')).last;
      await tester.ensureVisible(secondLabel);
      await tester.enterText(secondLabel, 'Work');
      await tester.pumpAndSettle();

      final addresses = di<ContactPageManager>().addresses;

      // No address is preferred by default.
      expect(di<ContactPageManager>().preferredAddress.value, isNull);

      // Mark the second address as preferred.
      await tester.tap(find.byKey(const Key('address_preferred')).last);
      await tester.pumpAndSettle();

      expect(
        di<ContactPageManager>().preferredAddress.value,
        same(addresses.last),
      );
      expect(
        di<ContactPageManager>().isPreferred(addresses.first),
        isFalse,
      );

      // Marking a different address preferred moves the preference.
      di<ContactPageManager>().setPreferredAddress(addresses.first);
      await tester.pumpAndSettle();
      expect(
        di<ContactPageManager>().preferredAddress.value,
        same(addresses.first),
      );
      expect(
        di<ContactPageManager>().isPreferred(addresses.last),
        isFalse,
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