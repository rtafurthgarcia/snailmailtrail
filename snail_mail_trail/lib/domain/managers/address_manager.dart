import 'package:command_it/command_it.dart';
import 'package:flutter/foundation.dart';
import 'package:snail_mail_trail/data/models.dart';

abstract class AddressManager {
  ValueNotifier<int> get id;
  ValueNotifier<String?> get street;
  ValueNotifier<String?> get city;
  ValueNotifier<String?> get state;
  ValueNotifier<String?> get postalCode;
  ValueNotifier<String?> get country;
  ValueNotifier<String?> get isoCountryCode;
  ValueNotifier<String?> get subAdministrativeArea;
  ValueNotifier<String?> get subLocality;
  ValueNotifier<String?> get poBox;
  ValueNotifier<String?> get neighborhood;
  ValueNotifier<String?> get label;

  Command<Address, void> get loadAddressCommand;
}
