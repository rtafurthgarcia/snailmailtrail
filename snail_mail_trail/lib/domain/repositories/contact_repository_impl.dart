import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/services/database_service.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository.dart';
import 'package:snail_mail_trail/objectbox.g.dart';

class ContactRepositoryImpl implements ContactRepository {
  final DatabaseService _database;
  late final Box<Contact> _contactBox;
  final List<Contact> displayedContacts = List.empty(growable: true); 

  ContactRepositoryImpl(this._database) {
    if (_database.store == null) {
      throw ObjectBoxException("Data store not initialised!");
    }

    _contactBox = _database.store!.box<Contact>();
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
    return query.find();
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
}