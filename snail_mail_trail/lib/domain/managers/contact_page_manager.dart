import 'package:command_it/command_it.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';

abstract class ContactPageManager {
  ValueNotifier<DateTime?> get dateOfBirth;
  ValueNotifier<String?> get firstName;
  ValueNotifier<bool> get isMe;
  ValueNotifier<String?> get lastName;
  ValueNotifier<String?> get middleName;
  ListNotifier<Address> get addresses;
  ValueNotifier<Address?> get preferredAddress;
  ValueNotifier<bool> get formOk;
  ValueNotifier<bool> get formModified;

  Command<int?, void> get loadContactFromIdCommand;
  Command<void, int> get updateContactCommand;
  Command<void, void> get addAddressCommand;
  Command<Address, bool> get deleteAddressCommand;
  Command<void, bool> get deleteContactCommand; 

  /// Returns whether [address] is the contact's preferred address.
  bool isPreferred(Address? address);

  /// Sets [address] as the contact's preferred address, or clears the
  /// preference when [address] is `null`.
  void setPreferredAddress(Address? address);
}