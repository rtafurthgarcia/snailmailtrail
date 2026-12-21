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
  ListNotifier<Address> addresses = ListNotifier<Address>();
  @override
  final preferredAddress = ValueNotifier<Address?>(null);

  ContactPageManagerImpl(this._repository);

  Contact? _contact;

  @override
  late final loadContactFromIdCommand = Command.createAsyncNoResult<int>(
    (id) async {
      final contact = await _repository.getContact(id);
      _contact = contact;
      firstName.value = contact.firstName;
      lastName.value = contact.lastName;
      middleName.value = contact.middleName;
      dateOfBirth.value = contact.dateOfBirth;
      isMe.value = contact.isMe;
      addresses = ListNotifier<Address>(data: contact.addresses);
      preferredAddress.value = contact.preferedAddress.target;
    }
  );
  
  @override
  late final updateContactCommand = Command.createAsyncNoParam<int>(
    () async {
      final contact = _contact ?? Contact();
      contact
        ..id = id.value
        ..firstName = firstName.value ?? ''
        ..lastName = lastName.value ?? ''
        ..middleName = middleName.value
        ..dateOfBirth = dateOfBirth.value
        ..isMe = isMe.value;

      contact.addresses.addAll(addresses);
      contact.preferedAddress.target = preferredAddress.value;
      contact.id = await _repository.saveContactWithAddresses(contact);
      id.value = contact.id;
      return id.value;
    }, initialValue: 0
  )..pipeToCommand(loadContactFromIdCommand);

  @override
  bool isPreferred(Address? address) {
    final preferred = preferredAddress.value;
    if (address == null || preferred == null) {
      return false;
    }
    if (address.id != 0 && preferred.id != 0) {
      return address.id == preferred.id;
    }
    return identical(address, preferred);
  }

  @override
  void setPreferredAddress(Address? address) {
    preferredAddress.value = address;
    _contact?.preferedAddress.target = address;
  }
}