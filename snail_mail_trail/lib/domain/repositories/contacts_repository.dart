import 'package:snail_mail_trail/data/models.dart';

abstract class ContactsRepository {
  Future<List<Contact>> getContacts({int offset = 0, int limit = 20});
  Future<Contact> getContact(int id);
  Future<void> insertContact(Contact newContact);
  Future<void> updateContact(Contact updatedContact);
  Future<void> deleteContact(int id);
  Future<void> importContactsLocal();
  Future<void> importContactsFile(String path);
  Future<Address> getSpecificAddress(int addressOfContactId);
  Future<void> insertAddressToContact(Address newAddress, Contact originalContact);
  Future<void> updateAddressOfContact(Address updatedAddress, Contact originalContact);
  Future<void> deleteAddressOfContact(int id, Contact originalContact); 
}