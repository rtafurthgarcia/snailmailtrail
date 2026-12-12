import 'package:snail_mail_trail/data/models.dart';

abstract class ContactRepository {
  Future<List<Contact>> getContacts({int offset = 0, int limit = 20});
  Future<void> insertContact(Contact newContact);
  Future<void> deleteContact(int id);
  Future<void> importContactsLocal();
  Future<void> importContactsFile(String path);
  Future<void> insertAddressToContact(Address newAddress, Contact originalContact);
  Future<void> updateAddressOfContact(Address updatedAddress, Contact originalContact);
  Future<void> deleteAddressOfContact(int id, Contact originalContact); 
}