import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/data/other.dart';

abstract class ContactsRepository {
  Future<List<Contact>> searchContacts(String keywords, bool importedOnly);
  Future<Contact> getContact(int id);
  Future<int> saveContactWithAddresses(Contact contact);
  Future<RelatedMails> getMailsFromContact(int contactId);
  Future<bool> deleteContact(int id);
  Future<void> importContactsLocal();
  Future<void> importContactsFile(String path);
  Future<Address> getSpecificAddress(int addressId);
  Future<bool> deleteAddress(int id);
}