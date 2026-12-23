import 'package:command_it/command_it.dart';
import 'package:flutter/foundation.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';

class ContactPageManagerImpl implements ContactPageManager {
  final ContactsRepository _repository;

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
  @override
  final formOk = ValueNotifier<bool>(true);
  @override
  final formModified = ValueNotifier<bool>(false);

  ContactPageManagerImpl(this._repository);

  var _contact = Contact();

  @override
  late final loadContactFromIdCommand = Command.createAsyncNoResult<int?>((
    id,
  ) async {
    if (id != null) {
      _contact = await _repository.getContact(id);
    }
    firstName.value = _contact.firstName;
    lastName.value = _contact.lastName;
    middleName.value = _contact.middleName;
    dateOfBirth.value = _contact.dateOfBirth;
    isMe.value = _contact.isMe;
    addresses = ListNotifier<Address>(data: _contact.addresses)..sort((a, b) => a.id.compareTo(b.id));
    preferredAddress.value = _contact.preferedAddress.target;
  });

  @override
  late final updateContactCommand = Command.createAsyncNoParam<int>(() async {
    _contact
      ..firstName = firstName.value ?? ''
      ..lastName = lastName.value ?? ''
      ..middleName = middleName.value
      ..dateOfBirth = dateOfBirth.value
      ..isMe = isMe.value;
    _contact.addresses.setAll(0, addresses.value);
    _contact.preferedAddress.target = preferredAddress.value;
    return _repository.saveContactWithAddresses(_contact);
  }, initialValue: 0);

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
    _contact.preferedAddress.target = address;
    formModified.value = true;
    
  }

  @override
  late final addAddressCommand = Command.createSyncNoParamNoResult(() {
    addresses.add(Address());
    formModified.value = true; 
    formOk.value = false;
  },);

  @override
  late final deleteAddressCommand = Command.createAsync<Address, bool>((address) async {
    if (address.id == 0) {
      addresses.remove(address);
      return true;
    }

    final result = await _repository.deleteAddress(address.id);
    if (result) {
      addresses.remove(address);
    }

    formModified.value = true;
    return result;
  }, initialValue: false);

  @override
  late final deleteContactCommand = Command.createAsyncNoParam(() {
    if (_contact.id == 0) {
      return Future.value(false);
    }
    
    return _repository.deleteContact(_contact.id);
    
  }, initialValue: false);
}
