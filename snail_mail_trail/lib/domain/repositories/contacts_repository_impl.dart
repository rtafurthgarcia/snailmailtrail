import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/objectbox.g.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  final DatabaseService _database;
  late final Box<Contact> _contactBox;
  late final Box<AddressOfContact> _addressBox;
  final List<Contact> displayedContacts = List.empty(growable: true); 

  ContactsRepositoryImpl(this._database) {
    if (_database.store == null) {
      throw ObjectBoxException("Data store not initialised!");
    }

    _contactBox = _database.store!.box<Contact>();
    _addressBox = _database.store!.box<AddressOfContact>();
  }

  @override
  Future<void> deleteAddressOfContact(int id, Contact originalContact) {
    // TODO: implement deleteAddressOfContact
    throw UnimplementedError();
  }

  @override
  Future<void> deleteContact(int id) {
    // TODO: implement deleteContact
    throw UnimplementedError();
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
  Future<void> insertAddressToContact(Address newAddress, Contact originalContact) {
    // TODO: implement insertAddressToContact
    throw UnimplementedError();
  }

  @override
  Future<void> insertContact(Contact newContact) {
    // TODO: implement insertContact
    throw UnimplementedError();
  }

  @override
  Future<void> updateAddressOfContact(Address updatedAddress, Contact originalContact) {
    // TODO: implement updateAddressOfContact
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
  Future<void> updateContact(Contact updatedContact) async {
    final contact = await _contactBox.getAsync(updatedContact.id);
    if (contact == null) {
      throw Exception("Contact with id ${updatedContact.id} not found");
    }
    await _contactBox.putAsync(updatedContact);
  }

  @override
  Future<Address> getSpecificAddress(int addressOfContactId) async {
    final address = await _addressBox.getAsync(addressOfContactId);
    if (address == null || address.address.target == null) {
      throw Exception("Address of contact with id $addressOfContactId not found");
    }
    return address.address.target!;
  }
}