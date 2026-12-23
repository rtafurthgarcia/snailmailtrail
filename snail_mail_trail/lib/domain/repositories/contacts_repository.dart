import 'package:snail_mail_trail/data/models.dart';

abstract class ContactsRepository {
  Future<List<Contact>> getContacts({int offset = 0, int limit = 20});
  Future<Contact> getContact(int id);
  Future<int> saveContactWithAddresses(Contact contact);
  Future<RelatedMails> getMailsFromContact(int contactId);
  Future<bool> deleteContact(int id);
  Future<void> importContactsLocal();
  Future<void> importContactsFile(String path);
  Future<Address> getSpecificAddress(int addressId);
  Future<bool> deleteAddress(int id);
}