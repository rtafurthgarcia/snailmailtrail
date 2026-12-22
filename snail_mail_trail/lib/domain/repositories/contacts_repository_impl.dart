import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/objectbox.g.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  final DatabaseService _database;
  late final Box<Contact> _contactBox;
  late final Box<Address> _addressBox;
  //late final Box<Mail> _mailBox;
  final List<Contact> displayedContacts = List.empty(growable: true); 

  ContactsRepositoryImpl(this._database) {
    if (_database.store == null) {
      throw ObjectBoxException("Data store not initialised!");
    }

    _contactBox = _database.store!.box<Contact>();
    _addressBox = _database.store!.box<Address>();
    //_mailBox = _database.store!.box<Mail>();
  }

  @override
  Future<bool> deleteAddress(int id) => _addressBox.removeAsync(id);

  @override
  Future<bool> deleteContact(int id) async {
    Contact? contact = await _contactBox.getAsync(id);

    if (contact == null) {
      throw Exception("Contact with id $id not found");
    }

    var builder = _contactBox.query(Contact_.id.equals(id));
    builder
      .backlink(Address_.contact)
      .backlink(Mail_.sender);
    var query = builder.build();
    final addressesWhereSender = await query.findAsync();

    if (addressesWhereSender.isNotEmpty){
      throw Exception("Contact with id $id is still referenced by incoming mail");
    }

    builder = _contactBox.query(Contact_.id.equals(id));
    builder
      .backlink(Address_.contact)
      .backlink(Mail_.receiver);
    query = builder.build();
    final addressesWhereReceiver = await query.findAsync();

    if (addressesWhereReceiver.isNotEmpty){
      throw Exception("Contact with id $id is still referenced by outgoing mail");
    } 

    _addressBox.removeManyAsync(contact.addresses.map((element) => element.id).toList());
    contact.addresses.clear();
    return _contactBox.removeAsync(id);
  }

  @override
  Future<List<Contact>> getContacts({int offset = 0, int limit = 20}) async {    
    final query = _contactBox.query().build()
      ..offset = offset
      ..limit = limit;
    return query.findAsync();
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
    final contact = await _contactBox.getAsync(id);
    if (contact == null) {
      throw Exception("Contact with id $id not found");
    }
    return contact;
  }

  @override
  Future<int> saveContactWithAddresses(Contact contact) async {
    contact.addresses.where((element) => element.id > 0).forEach(_addressBox.putAsync);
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
}