import 'package:command_it/command_it.dart';
import 'package:listen/src/listen.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/address_widget_manager.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';

class AddressWidgetManagerImpl implements AddressWidgetManager {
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

  @override
  final preferred = ValueNotifier<bool>(false);

  final ContactsRepository _repository;

  AddressWidgetManagerImpl(this._repository);

  @override
  late final loadAddressFromContactIdCommand = Command.createAsyncNoResult<AddressOfContact>(
    (addressOfContact) async {
      var address = Address();
      if (addressOfContact.id > 0) {
        address = await _repository.getSpecificAddress(addressOfContact.id);
      } 

      id.value = address.id;
      city.value = address.city;
      country.value = address.country;
      label.value = addressOfContact.label;
      neighborhood.value = address.neighborhood;
      poBox.value = address.poBox;
      state.value = address.state;
      street.value = address.street;
      subAdministrativeArea.value = address.subAdministrativeArea;
      subLocality.value = address.subLocality;
      postalCode.value = address.postalCode;
      preferred.value = addressOfContact.preferred;
    }
  );
  
  @override
  late final updateAddressCommand = Command.createAsyncNoResult(
    (addressOfContact) async {
      throw UnimplementedError();
    }
  );
}