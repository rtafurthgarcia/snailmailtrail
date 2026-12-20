import 'package:command_it/command_it.dart';
import 'package:flutter/foundation.dart';
import 'package:listen/src/listen.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';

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
  @override
  ListNotifier<AddressOfContact> addresses = ListNotifier<AddressOfContact>();

  ContactPageManagerImpl(this._repository);
  late final Contact _contact;

  @override
  late final loadContactFromIdCommand = Command.createAsyncNoResult<int>(
    (id) async {
      final _contact = await _repository.getContact(id);
      firstName.value = _contact.firstName;
      lastName.value = _contact.lastName;
      middleName.value = _contact.middleName;
      dateOfBirth.value = _contact.dateOfBirth;
      isMe.value = _contact.isMe;
      addresses = ListNotifier<AddressOfContact>(data: _contact.addresses);
    }
  );
  
  @override
  late final updateContactCommand = Command.createAsyncNoParamNoResult(
    () async {
      _contact
        ..id = id.value
        ..firstName = firstName.value ?? ''
        ..lastName = lastName.value ?? ''
        ..middleName = middleName.value
        ..dateOfBirth = dateOfBirth.value
        ..isMe = isMe.value;
      
      //await _repository.updateContact(contact);
    }
  );
}