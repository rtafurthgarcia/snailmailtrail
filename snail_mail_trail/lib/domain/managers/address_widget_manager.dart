import 'package:command_it/command_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';

abstract class AddressWidgetManager {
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
  ValueNotifier<bool> get preferred;

  Command<AddressOfContact, void> get loadAddressFromContactIdCommand;
  Command<AddressOfContact, void> get updateAddressCommand;
}