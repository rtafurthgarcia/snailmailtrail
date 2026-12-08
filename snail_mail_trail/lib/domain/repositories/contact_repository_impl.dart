import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository.dart';

class ContactRepositoryImpl extends ContactRepository {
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
  Future<List<Contact>> getContacts() {
    // TODO: implement getContacts
    throw UnimplementedError();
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