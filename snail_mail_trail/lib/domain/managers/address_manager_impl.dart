import 'package:command_it/command_it.dart';
import 'package:flutter/foundation.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/address_manager.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';

class AddressManagerImpl implements AddressManager {
  @override
  final id = ValueNotifier<int>(0);

  @override
  final city = ValueNotifier<String?>(null);

  @override
  final country = ValueNotifier<String?>(null);

  @override
  final label = ValueNotifier<String?>(null);

  @override
  final neighborhood = ValueNotifier<String?>(null);

  @override
  final poBox = ValueNotifier<String?>(null);

  @override
  final state = ValueNotifier<String?>(null);

  @override
  final street = ValueNotifier<String?>(null);

  @override
  final isoCountryCode = ValueNotifier<String?>(null);

  @override
  final subAdministrativeArea = ValueNotifier<String?>(null);

  @override
  final subLocality = ValueNotifier<String?>(null);

  @override
  final postalCode = ValueNotifier<String?>(null);

  final ContactsRepository _repository;

  AddressManagerImpl(this._repository);

  @override
  late final loadAddressCommand = Command.createAsyncNoResult<Address>(
    (address) async {
      var loaded = address;
      if (address.id > 0) {
        loaded = await _repository.getSpecificAddress(address.id);
      }

      id.value = loaded.id;
      city.value = loaded.city;
      country.value = loaded.country;
      label.value = loaded.label;
      neighborhood.value = loaded.neighborhood;
      poBox.value = loaded.poBox;
      state.value = loaded.state;
      street.value = loaded.street;
      isoCountryCode.value = loaded.isoCountryCode;
      subAdministrativeArea.value = loaded.subAdministrativeArea;
      subLocality.value = loaded.subLocality;
      postalCode.value = loaded.postalCode;
    },
  );
}
