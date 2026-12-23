import 'package:rand/rand.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/objectbox.g.dart';

class StillLinkedMailException implements Exception {
  StillLinkedMailException(this.message);

  final String message;

  @override
  String toString() => "StillLinkedMailException: $message";
}

class ContactsRepositoryImpl implements ContactsRepository {
  final DatabaseService _database;
  late final Box<Contact> _contactBox;
  late final Box<Address> _addressBox;
  late final Box<Mail> _mailBox;
  final List<Contact> displayedContacts = List.empty(growable: true);

  ContactsRepositoryImpl(this._database) {
    if (_database.store == null) {
      throw ObjectBoxException("Data store not initialised!");
    }

    _contactBox = _database.store!.box<Contact>();
    _addressBox = _database.store!.box<Address>();
    _mailBox = _database.store!.box<Mail>();
  }

  Future<List<Contact>> seedContacts(int count) {
    final contacts = List.generate(
      count,
      (i) => Contact()
        ..firstName = Rand.firstName()
        ..lastName = Rand.lastName()
        ..middleName = Rand.boolean() ? Rand.firstName() : null
        ..dateOfBirth = Rand.dateTime(max: DateTime.now())
        ..isImported = Rand.boolean(trueChance: 30.0)
        ..isMe = i == 0
        ..addresses.add(
          Address()
            ..label = 'Home'
            ..street = Rand.words()
            ..city = Rand.city()
            ..state = Rand.word()
            ..postalCode = Rand.integer().toString(),
        ),
    );
    _contactBox.putMany(contacts);
    return Future.value(contacts);
  }

  @override
  Future<bool> deleteAddress(int id) async {
    Address? address = await _addressBox.getAsync(id);

    if (address == null) {
      throw Exception("Address with id $id not found");
    }

    var builder = _addressBox.query(Address_.id.equals(id));
    builder.backlink(Mail_.sender);
    var query = builder.build();
    final addressesWhereSender = await query.findAsync();

    if (addressesWhereSender.isNotEmpty) {
      throw StillLinkedMailException(
        "Address with id $id is still referenced by incoming mail",
      );
    }

    builder = _addressBox.query(Address_.id.equals(id));
    builder.backlink(Mail_.receiver);
    query = builder.build();
    final addressesWhereReceiver = await query.findAsync();

    if (addressesWhereReceiver.isNotEmpty) {
      throw StillLinkedMailException(
        "Address with id $id is still referenced by outgoing mail",
      );
    }

    return _addressBox.removeAsync(id);
  }

  @override
  Future<bool> deleteContact(int id) async {
    Contact? contact = await _contactBox.getAsync(id);

    if (contact == null) {
      throw ObjectBoxException("Contact with id $id not found");
    }

    var builder = _contactBox.query(Contact_.id.equals(id));
    builder.backlink(Address_.contact).backlink(Mail_.sender);
    var query = builder.build();
    final addressesWhereSender = await query.findAsync();

    if (addressesWhereSender.isNotEmpty) {
      throw StillLinkedMailException(
        "Contact with id $id is still referenced by incoming mail(s)",
      );
    }

    builder = _contactBox.query(Contact_.id.equals(id));
    builder.backlink(Address_.contact).backlink(Mail_.receiver);
    query = builder.build();
    final addressesWhereReceiver = await query.findAsync();

    if (addressesWhereReceiver.isNotEmpty) {
      throw StillLinkedMailException(
        "Contact with id $id is still referenced by outgoing mail(s)",
      );
    }

    _addressBox.removeManyAsync(
      contact.addresses.map((element) => element.id).toList(),
    );
    contact.addresses.clear();
    return _contactBox.removeAsync(id);
  }

  @override
  Future<List<Contact>> searchContacts(String keywords, bool importedOnly) async {
    Condition<Contact>? conditions;
    
    if (importedOnly) {
      conditions = (Contact_.isImported.equals(true));
    }

    if (keywords != "") {
      final list = keywords.split(" ");

      if (conditions != null) {
        conditions = conditions & (Contact_.firstName.oneOf(list)
          | Contact_.lastName.oneOf(list)
          | Contact_.firstName.contains(keywords)
          | Contact_.lastName.contains(keywords));
      } else {
        conditions = Contact_.firstName.oneOf(list)
          | Contact_.lastName.oneOf(list)
          | Contact_.firstName.contains(keywords)
          | Contact_.lastName.contains(keywords);
      }
    }

    final query = _contactBox.query(conditions);
    return Future.value(query.build().find());
  }

  @override
  Future<void> importContactsFile(String path) {
    // TODO: implement importContactsFile
    throw UnimplementedError();
  }

  @override
  Future<void> importContactsLocal() {
    // TODO: implement importContactsLocal
    throw UnimplementedError();
  }

  @override
  Future<Contact> getContact(int id) async {
    final contact = _contactBox.get(id);
    if (contact == null) {
      throw ObjectBoxException("Contact with id $id not found");
    }
    return Future.value(contact);
  }

  @override
  Future<int> saveContactWithAddresses(Contact contact) async {
    contact.addresses
        .where((element) => element.id > 0)
        .forEach(_addressBox.putAsync);
    return _contactBox.putAsync(contact);
  }

  @override
  Future<Address> getSpecificAddress(int addressId) async {
    final address = await _addressBox.getAsync(addressId);
    if (address == null) {
      throw Exception("Address with id $addressId not found");
    }
    return address;
  }

  @override
  Future<RelatedMails> getMailsFromContact(int id) async {
    Contact? contact = await _contactBox.getAsync(id);

    if (contact == null) {
      throw ObjectBoxException("Contact with id $id not found");
    }

    var builder = _mailBox.query();
    builder.link(Mail_.sender).link(Address_.contact, Contact_.id.equals(id));
    var query = builder.build();
    final sentMail = await query.findAsync();

    builder = builder = _mailBox.query();
    builder.link(Mail_.receiver).link(Address_.contact, Contact_.id.equals(id));
    query = builder.build();
    final receivedMail = await query.findAsync();

    return RelatedMails(contactId: id, received: sentMail, sent: receivedMail);
  }
}
