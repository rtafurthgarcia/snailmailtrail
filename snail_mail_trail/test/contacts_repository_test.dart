import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:objectbox/objectbox.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository_impl.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/objectbox.g.dart' show openStore;
import 'package:rand/rand.dart';

/// Thin adapter exposing a real on-disk ObjectBox [Store] through the
/// [DatabaseService] contract that [ContactsRepositoryImpl] depends on.
/// The database itself is a genuine ObjectBox store - nothing is mocked.
class TestDatabaseService implements DatabaseService {
  TestDatabaseService(this.store);

  @override
  final Store? store;

  @override
  Future<void> initStore() async {}
}

Future<List<Contact>> seedContacts(Box<Contact> box, int count) {
  final contacts = List.generate(
    count,
    (i) => Contact()
      ..firstName = Rand.firstName()
      ..lastName = Rand.lastName()
      ..middleName = Rand.boolean() ? Rand.firstName() : null
      ..dateOfBirth = Rand.dateTime(max: DateTime.now())
      ..isMe = i == 0
      ..addresses.add(
        Address()
          ..label = 'Home'
          ..street = Rand.words()
          ..city = Rand.city()
          ..state = Rand.word()
          ..postalCode = Rand.integer().toString(),
      )
  );
  box.putMany(contacts);
  return Future.value(contacts);
}

void main() {
  late Directory tempDir;
  late Store store;
  late Box<Contact> contactBox;
  late Box<Address> addressBox;
  late ContactsRepositoryImpl repository;

  setUp(() async {
    Rand.seed();
    tempDir = await Directory.systemTemp.createTemp('contacts_repository_test');
    store = await openStore(directory: tempDir.path);
    repository = ContactsRepositoryImpl(TestDatabaseService(store));
    contactBox = store.box<Contact>();
    addressBox = store.box<Address>();
  });

  tearDown(() async {
    store.close();
    await tempDir.delete(recursive: true);
  });

  group('constructor', () {
    test(
      'throws ObjectBoxException when the data store is not initialised',
      () {
        expect(
          () => ContactsRepositoryImpl(TestDatabaseService(null)),
          throwsA(
            isA<ObjectBoxException>().having(
              (e) => e.message,
              'message',
              'Data store not initialised!',
            ),
          ),
        );
      },
    );
  });

  group('getContacts', () {
    test('returns an empty list when no contacts are stored', () async {
      expect(await repository.getContacts(), isEmpty);
    });

    test('returns all stored contacts', () async {
      final seeded = await seedContacts(contactBox, 3);

      final contacts = await repository.getContacts();

      expect(contacts, hasLength(3));
      expect(
        contacts.map((c) => c.id).toSet(),
        seeded.map((c) => c.id).toSet(),
      );
    });

    test('limits the number of returned contacts', () async {
      await seedContacts(contactBox, 25);

      expect(await repository.getContacts(limit: 5), hasLength(5));
    });

    test('honors offset and limit to page through contacts', () async {
      final seeded = await seedContacts(contactBox, 25);

      final firstPage = await repository.getContacts();
      final secondPage = await repository.getContacts(offset: 20, limit: 20);

      expect(firstPage, hasLength(20));
      expect(secondPage, hasLength(5));

      final allIds = {
        ...firstPage.map((c) => c.id),
        ...secondPage.map((c) => c.id),
      };
      expect(allIds, seeded.map((c) => c.id).toSet());
    });
  });

  group('getContact', () {
    test('returns the contact with the given id', () async {
      final seeded = await seedContacts(contactBox, 3);
      final target = seeded[1];

      final contact = await repository.getContact(target.id);

      expect(contact.id, target.id);
      expect(contact.firstName, isNotNull);
      expect(contact.lastName, isNotNull);
      expect(contact.dateOfBirth, isNotNull);
      expect(contact.isMe, isFalse);
    });

    test('throws when the contact does not exist', () async {
      await expectLater(
        repository.getContact(123456),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Contact with id 123456 not found'),
          ),
        ),
      );
    });
  });

  group('saveContactWithAddresses', () {
    test('persists updated fields for an existing contact', () async {
      // arrange 
      final seeded = (await seedContacts(contactBox, 1)).single;
      final dateOfBirth = DateTime.utc(1990, 1, 2);

      // act    
      final updated = Contact()
        ..id = seeded.id
        ..firstName = 'Updated'
        ..middleName = 'Middle'
        ..lastName = 'Name'
        ..isMe = true
        ..dateOfBirth = dateOfBirth;

      final newAddress = Address()..city = "Made up"..country = "Amerikkka"..street = "Oaktree st 1"..postalCode = "12345";
      updated.addresses.add(newAddress);

      await repository.saveContactWithAddresses(updated);
      final persisted = contactBox.get(seeded.id);

      // assert
      expect(persisted, isNotNull);
      expect(persisted!.firstName, 'Updated');
      expect(persisted.middleName, 'Middle');
      expect(persisted.lastName, 'Name');
      expect(persisted.isMe, isTrue);
      expect(
        persisted.dateOfBirth?.millisecondsSinceEpoch,
        dateOfBirth.millisecondsSinceEpoch,
      );
      expect(persisted.addresses.length, 2);
      expect(persisted.addresses.first.city, seeded.addresses.first.city);
      expect(persisted.addresses.first.street, seeded.addresses.first.street);
      expect(persisted.addresses.first.postalCode, seeded.addresses.first.postalCode);
      expect(persisted.addresses.first.country, seeded.addresses.first.country);
      expect(persisted.addresses.last.id, isNot(0));
      expect(persisted.addresses.last.city, newAddress.city);
      expect(persisted.addresses.last.street, newAddress.street);
      expect(persisted.addresses.last.postalCode, newAddress.postalCode);
      expect(persisted.addresses.last.country, newAddress.country);
    });
  });

  group('getSpecificAddress', () {
    test('returns the address with the given id', () async {
      final address = Address()
        ..label = 'Home'
        ..formatted = 'Unter den Linden 1, 10117 Berlin'
        ..street = 'Unter den Linden 1'
        ..city = 'Berlin'
        ..country = 'Germany';
      addressBox.put(address);

      final result = await repository.getSpecificAddress(address.id);

      expect(result.id, address.id);
      expect(result.city, 'Berlin');
      expect(result.country, 'Germany');
      expect(result.street, 'Unter den Linden 1');
    });

    test('throws when the address does not exist', () async {
      await expectLater(
        repository.getSpecificAddress(1),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Address with id 1 not found'),
          ),
        ),
      );
    });
  });
}
