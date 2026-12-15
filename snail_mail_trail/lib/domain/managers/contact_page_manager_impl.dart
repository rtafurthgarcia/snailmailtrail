import 'package:listen/src/listen.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:watch_it/watch_it.dart';

class ContactPageManagerImpl implements ContactPageManager {

  final ContactsRepository _repository;

  @override
  final id = ValueNotifier<int>(0);
  @override
  final firstName = ValueNotifier<String?>(null);
  @override
  final lastName = ValueNotifier<String?>(null);
  @override
  final middleName = ValueNotifier<String?>(null);
  @override
  final dateOfBirth = ValueNotifier<DateTime?>(null);
  @override
  final isMe = ValueNotifier<bool>(false);

  ContactPageManagerImpl(this._repository);

  @override
  void fromContact(Contact contact) {
    id.value = contact.id;
    firstName.value = contact.firstName;
    lastName.value = contact.lastName;
    middleName.value = contact.middleName;
    dateOfBirth.value = contact.dateOfBirth;
    isMe.value = contact.isMe;
  }

  @override
  Future<void> updateContact() async{
    await _repository.updateContact(
      Contact()
        ..id = id.value
        ..firstName = firstName.value
        ..lastName = lastName.value
        ..middleName = middleName.value
        ..dateOfBirth = dateOfBirth.value
        ..isMe = isMe.value,
    );
  }
}