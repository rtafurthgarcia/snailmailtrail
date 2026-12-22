

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rand/rand.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager_impl.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository_impl.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/objectbox.g.dart';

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
  late ContactPageManager manager;

  setUp(() async {
    Rand.seed();
    tempDir = await Directory.systemTemp.createTemp('contact_page_manager_test');
    store = await openStore(directory: tempDir.path);
    repository = ContactsRepositoryImpl(TestDatabaseService(store));
    manager = ContactPageManagerImpl(repository);
    contactBox = store.box<Contact>();
    addressBox = store.box<Address>();
  });

  tearDown(() async {
    store.close();
    await tempDir.delete(recursive: true);
  });

  group('initial state', () {
    test('exposes empty notifiers for a newly created manager', () {
      expect(manager.firstName.value, isNull);
      expect(manager.lastName.value, isNull);
      expect(manager.middleName.value, isNull);
      expect(manager.dateOfBirth.value, isNull);
      expect(manager.isMe.value, isFalse);
      expect(manager.addresses, isEmpty);
      expect(manager.preferredAddress.value, isNull);
      expect(manager.updateContactCommand.value, 0);
      expect(manager.deleteAddressCommand.value, isFalse);
    });
  });

  group('loadContactFromIdCommand', () {
    test('with a null id resets the notifiers to an empty contact', () async {
      await manager.loadContactFromIdCommand.runAsync(null);

      expect(manager.firstName.value, isNull);
      expect(manager.lastName.value, isNull);
      expect(manager.middleName.value, isNull);
      expect(manager.dateOfBirth.value, isNull);
      expect(manager.isMe.value, isFalse);
      expect(manager.addresses, isEmpty);
      expect(manager.preferredAddress.value, isNull);
    });

    test('with a valid id populates the notifiers from the stored contact',
        () async {
      final dateOfBirth = DateTime.utc(1815, 12, 10);
      final contact = Contact()
        ..firstName = 'Ada'
        ..middleName = 'Lovelace'
        ..lastName = 'Byron'
        ..dateOfBirth = dateOfBirth
        ..isMe = true;
      final address = Address()
        ..label = 'Home'
        ..street = '12 St James\'s Square'
        ..city = 'London';
      contact.addresses.add(address);
      contact.preferedAddress.target = address;
      contactBox.put(contact);

      await manager.loadContactFromIdCommand.runAsync(contact.id);

      expect(manager.firstName.value, 'Ada');
      expect(manager.middleName.value, 'Lovelace');
      expect(manager.lastName.value, 'Byron');
      expect(
        manager.dateOfBirth.value?.millisecondsSinceEpoch,
        dateOfBirth.millisecondsSinceEpoch,
      );
      expect(manager.isMe.value, isTrue);
      expect(manager.addresses, hasLength(1));
      expect(manager.addresses.single.street, '12 St James\'s Square');
      expect(manager.preferredAddress.value?.street, '12 St James\'s Square');
    });

    test('loads a seeded contact into the notifiers', () async {
      final seeded = await seedContacts(contactBox, 2);
      final target = seeded[1];

      await manager.loadContactFromIdCommand.runAsync(target.id);

      expect(manager.firstName.value, target.firstName);
      expect(manager.lastName.value, target.lastName);
      expect(manager.middleName.value, target.middleName);
      expect(manager.isMe.value, isFalse);
      expect(manager.addresses, hasLength(1));
      expect(manager.preferredAddress.value, isNull);
    });
  });

  group('updateContactCommand', () {
    test('persists a new contact and returns its assigned id', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      manager.firstName.value = 'Ada';
      manager.lastName.value = 'Lovelace';
      manager.middleName.value = 'Augusta';
      manager.isMe.value = true;

      final id = await manager.updateContactCommand.runAsync();

      expect(id, isNot(0));
      final persisted = contactBox.get(id)!;
      expect(persisted.firstName, 'Ada');
      expect(persisted.lastName, 'Lovelace');
      expect(persisted.middleName, 'Augusta');
      expect(persisted.isMe, isTrue);
    });

    test('persists addresses added to a new contact exactly once', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      manager.firstName.value = 'Ada';
      manager.lastName.value = 'Lovelace';
      manager.addresses.add(Address()..label = 'Home'..street = 'Street A');
      manager.addresses.add(Address()..label = 'Work'..street = 'Street B');

      final id = await manager.updateContactCommand.runAsync();

      final persisted = contactBox.get(id)!;
      expect(persisted.addresses, hasLength(2));
      expect(
        persisted.addresses.map((a) => a.label).toSet(),
        {'Home', 'Work'},
      );
    });

    test('updates an existing contact without duplicating its addresses',
        () async {
      final contact = Contact()..firstName = 'Ada'..lastName = 'Lovelace';
      contact.addresses.add(Address()..label = 'Home'..street = 'Street A');
      contactBox.put(contact);

      await manager.loadContactFromIdCommand.runAsync(contact.id);
      manager.firstName.value = 'Augusta';

      final id = await manager.updateContactCommand.runAsync();

      expect(id, contact.id);
      final persisted = contactBox.get(id)!;
      expect(persisted.firstName, 'Augusta');
      expect(persisted.lastName, 'Lovelace');
      expect(persisted.addresses, hasLength(1));
      expect(persisted.addresses.single.street, 'Street A');
    });

    test('persists the preferred address', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      manager.firstName.value = 'Ada';
      manager.lastName.value = 'Lovelace';
      manager.addresses.addAll([
        Address()..label = 'Home'..street = 'Street A',
        Address()..label = 'Work'..street = 'Street B',
      ]);
      manager.setPreferredAddress(manager.addresses[1]);

      final id = await manager.updateContactCommand.runAsync();

      final persisted = contactBox.get(id)!;
      expect(persisted.preferedAddress.target?.label, 'Work');
    });
  });

  group('isPreferred', () {
    test('returns false for a null address', () {
      expect(manager.isPreferred(null), isFalse);
    });

    test('returns false when no preferred address is set', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      final address = Address()..label = 'Home';
      manager.addresses.add(address);

      expect(manager.isPreferred(address), isFalse);
    });

    test('distinguishes the preferred address by identity for unsaved addresses',
        () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      final home = Address()..label = 'Home';
      final work = Address()..label = 'Work';
      manager.addresses.addAll([home, work]);

      manager.setPreferredAddress(work);

      expect(manager.isPreferred(work), isTrue);
      expect(manager.isPreferred(home), isFalse);
    });

    test('distinguishes the preferred address by id for persisted addresses',
        () async {
      final contact = Contact()..firstName = 'Ada'..lastName = 'Lovelace';
      contact.addresses.addAll([
        Address()..label = 'Home',
        Address()..label = 'Work',
      ]);
      contactBox.put(contact);

      await manager.loadContactFromIdCommand.runAsync(contact.id);
      manager.setPreferredAddress(manager.addresses[1]);

      expect(manager.isPreferred(manager.addresses[1]), isTrue);
      expect(manager.isPreferred(manager.addresses[0]), isFalse);
    });

    test('returns false once the preference is cleared', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      final address = Address()..label = 'Home';
      manager.addresses.add(address);
      manager.setPreferredAddress(address);
      manager.setPreferredAddress(null);

      expect(manager.isPreferred(address), isFalse);
    });
  });

  group('setPreferredAddress', () {
    test('updates the preferred address notifier', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      final address = Address()..label = 'Home';
      manager.addresses.add(address);

      manager.setPreferredAddress(address);

      expect(manager.preferredAddress.value, same(address));
    });

    test('clears the preference when passed null', () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      final address = Address()..label = 'Home';
      manager.addresses.add(address);
      manager.setPreferredAddress(address);

      manager.setPreferredAddress(null);

      expect(manager.preferredAddress.value, isNull);
    });
  });

  group('deleteAddressCommand', () {
    test('removes a new, unsaved address from the list and returns true',
        () async {
      await manager.loadContactFromIdCommand.runAsync(null);
      final address = Address()..label = 'Home';
      manager.addresses.add(address);

      final result = await manager.deleteAddressCommand.runAsync(address.id);

      expect(result, isTrue);
      expect(manager.addresses, isEmpty);
    });

    test('deletes a persisted address from the store and list and returns true',
        () async {
      final contact = Contact()..firstName = 'Ada'..lastName = 'Lovelace';
      final address = Address()
        ..label = 'Home'
        ..street = 'Street A'
        ..city = 'London'
        ..state = 'Greater London'
        ..postalCode = 'SW1A';
      contact.addresses.add(address);
      contactBox.put(contact);

      await manager.loadContactFromIdCommand.runAsync(contact.id);
      final loaded = manager.addresses.single;

      final result = await manager.deleteAddressCommand.runAsync(loaded.id);

      expect(result, isTrue);
      expect(manager.addresses, isEmpty);
      expect(addressBox.contains(loaded.id), isFalse);
    });

    test('keeps the address in the list and returns false when the store delete '
        'fails', () async {
      final contact = Contact()..firstName = 'Ada'..lastName = 'Lovelace';
      final address = Address()
        ..label = 'Home'
        ..street = 'Street A'
        ..city = 'London'
        ..state = 'Greater London'
        ..postalCode = 'SW1A';
      contact.addresses.add(address);
      contactBox.put(contact);

      await manager.loadContactFromIdCommand.runAsync(contact.id);
      final loaded = manager.addresses.single;
      await addressBox.removeAsync(loaded.id);

      final result = await manager.deleteAddressCommand.runAsync(loaded.id);

      expect(result, isFalse);
      expect(manager.addresses, hasLength(1));
    });
  });

  group('deleteContactCommand', () {
    test('is not implemented yet', () {
      expect(() => manager.deleteContactCommand, throwsUnimplementedError);
    });
  });
}