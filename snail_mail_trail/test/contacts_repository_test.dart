import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox/objectbox.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository_impl.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/objectbox.g.dart' show openStore;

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
      ..firstName = 'First $i'
      ..lastName = 'Last $i'
      ..isMe = i == 0,
  );
  box.putMany(contacts);
  return Future.value(contacts);
}

void main() {
  late Directory tempDir;
  late Store store;
  late Box<Contact> contactBox;
  late Box<Address> addressBox;
  late Box<AddressOfContact> addressOfContactBox;
  late ContactsRepositoryImpl repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('contacts_repository_test');
    store = await openStore(directory: tempDir.path);
    repository = ContactsRepositoryImpl(TestDatabaseService(store));
    contactBox = store.box<Contact>();
    addressBox = store.box<Address>();
    addressOfContactBox = store.box<AddressOfContact>();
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
      expect(contacts.map((c) => c.firstName).toSet(), {
        'First 0',
        'First 1',
        'First 2',
      });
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
      expect(contact.firstName, 'First 1');
      expect(contact.lastName, 'Last 1');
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
      final seeded = (await seedContacts(contactBox, 1)).single;
      final dateOfBirth = DateTime.utc(1990, 1, 2);

      final updated = Contact()
        ..id = seeded.id
        ..firstName = 'Updated'
        ..middleName = 'Middle'
        ..lastName = 'Name'
        ..isMe = true
        ..dateOfBirth = dateOfBirth;

      await repository.saveContactWithAddresses(updated);

      final persisted = contactBox.get(seeded.id);
      expect(persisted, isNotNull);
      expect(persisted!.firstName, 'Updated');
      expect(persisted.middleName, 'Middle');
      expect(persisted.lastName, 'Name');
      expect(persisted.isMe, isTrue);
      expect(
        persisted.dateOfBirth?.millisecondsSinceEpoch,
        dateOfBirth.millisecondsSinceEpoch,
      );
    });

    test('throws when the contact does not exist', () async {
      await expectLater(
        repository.saveContactWithAddresses(Contact()..id = 123456),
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

  group('getSpecificAddress', () {
    test(
      'returns the address linked to the given AddressOfContact id',
      () async {
        final address = Address()
          ..formatted = 'Unter den Linden 1, 10117 Berlin'
          ..street = 'Unter den Linden 1'
          ..city = 'Berlin'
          ..country = 'Germany';
        addressBox.put(address);

        final addressOfContact = AddressOfContact()
          ..label = 'Home'
          ..preferred = true
          ..address.target = address;
        addressOfContactBox.put(addressOfContact);

        final result = await repository.getSpecificAddress(addressOfContact.id);

        expect(result.id, address.id);
        expect(result.city, 'Berlin');
        expect(result.country, 'Germany');
        expect(result.street, 'Unter den Linden 1');
      },
    );

    test('throws when the AddressOfContact does not exist', () async {
      await expectLater(
        repository.getSpecificAddress(123456),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Address of contact with id 123456 not found'),
          ),
        ),
      );
    });

    test('throws when the AddressOfContact has no linked address', () async {
      final addressOfContact = AddressOfContact()..label = 'Home';
      addressOfContactBox.put(addressOfContact);

      await expectLater(
        repository.getSpecificAddress(addressOfContact.id),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains(
              'Address of contact with id ${addressOfContact.id} not found',
            ),
          ),
        ),
      );
    });
  });
}
