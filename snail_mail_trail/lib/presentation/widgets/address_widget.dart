import 'dart:io' show Platform;

import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/address_manager.dart';
import 'package:snail_mail_trail/domain/managers/address_manager_impl.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:watch_it/watch_it.dart';

class AddressWidget extends WatchingWidget {
  const AddressWidget({super.key, required this.address});

  final Address? address;

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      // creates a scope when the widget mounts and automatically cleans it up on dispose:
      pushScope(
        init: (getIt) {
          getIt.registerSingleton<AddressManager>(
            AddressManagerImpl(di.get()),
          );
        },
      );
      if (address != null) {
        di<AddressManager>().loadAddressCommand.run(address);
      }
    });

    final isLoading = watchValue(
      (ContactPageManager m) => m.loadContactFromIdCommand.isRunning,
    );
    watchValue((ContactPageManager m) => m.preferredAddress);
    final street = watchValue((AddressManager m) => m.street);
    final city = watchValue((AddressManager m) => m.city);
    final state = watchValue((AddressManager m) => m.state);
    final postalCode = watchValue((AddressManager m) => m.postalCode);
    final country = watchValue((AddressManager m) => m.country);
    final isoCountryCode = watchValue((AddressManager m) => m.isoCountryCode);
    final subAdministrativeArea = watchValue((AddressManager m) => m.subAdministrativeArea);
    final subLocality = watchValue((AddressManager m) => m.subLocality);
    final poBox = watchValue((AddressManager m) => m.poBox);
    final neighborhood = watchValue((AddressManager m) => m.neighborhood);

    return isLoading ? const CircularProgressIndicator() : Column(
      children: [
        FormBuilderTextField(
          key: const Key('address_label'),
          name: 'label',
          initialValue: address?.label,
          decoration: const InputDecoration(labelText: "Label"),
          onChanged: (value) {
            if (address != null) {
              address!.label = value ?? '';
            }
          },
          validator: (value) {
            final labelText = value?.trim() ?? '';
            if (labelText.isEmpty) {
              return 'Label is required';
            }
            final isDuplicate = di<ContactPageManager>().addresses.any(
              (a) =>
                  !identical(a, address) &&
                  (a.label ?? '').trim().toLowerCase() ==
                      labelText.toLowerCase(),
            );
            return isDuplicate ? 'Labels must be unique' : null;
          },
        ),

        FormBuilderTextField(
          key: const Key('address_street'),
          decoration: const InputDecoration(labelText: "Street"),
          name: 'street',
          initialValue: street ?? "",
          validator: FormBuilderValidators.required(),
        ),
        FormBuilderTextField(
          key: const Key('address_city'),
          decoration: const InputDecoration(labelText: "City"),
          name: 'city',
          initialValue: city ?? "",
        ),
        FormBuilderTextField(
          key: const Key('address_state'),
          decoration: const InputDecoration(labelText: "State"),
          name: 'state',
          initialValue: state ?? "",
        ),
        FormBuilderTextField(
          key: const Key('address_postalCode'),
          decoration: const InputDecoration(labelText: "Postal code"),
          name: 'postalCode',
          initialValue: postalCode ?? "",
          validator: FormBuilderValidators.required(),
        ),
        FormBuilderTextField(
          key: const Key('address_country'),
          decoration: const InputDecoration(labelText: "Country"),
          name: 'country',
          initialValue: country ?? "",
          validator: FormBuilderValidators.required(),
        ),

        if (Platform.isIOS)
          FormBuilderTextField(
            key: const Key('address_isoCountryCode'),
            name: 'isoCountryCode',
            initialValue: isoCountryCode,
            decoration: const InputDecoration(labelText: "ISO Country Code"),
          ),
        if (Platform.isIOS)
          FormBuilderTextField(
            key: const Key('address_subAdministrativeArea'),
            name: 'subAdministrativeArea',
            initialValue: subAdministrativeArea,
            decoration: const InputDecoration(labelText: "Sub administrative area"),
          ),
        if (Platform.isIOS)
          FormBuilderTextField(
            key: const Key('address_subLocality'),
            name: 'subLocality',
            initialValue: subLocality,
            decoration: const InputDecoration(labelText: "Sub locality"),
          ),
        if (Platform.isAndroid)
          FormBuilderTextField(
            key: const Key('address_poBox'),
            name: 'poBox',
            initialValue: poBox,
            decoration: const InputDecoration(labelText: "PO Box"),
          ),
        if (Platform.isAndroid)
          FormBuilderTextField(
            key: const Key('address_neighborhood'),
            name: 'neighborhood',
            initialValue: neighborhood,
            decoration: const InputDecoration(labelText: "Neighborhood"),
          ),

        FormBuilderCheckbox(
          key: const Key('address_preferred'),
          name: 'preferred',
          title: const Text("Preferred address"),
          initialValue: di<ContactPageManager>().isPreferred(address),
          onChanged: (isPreferred) {
            final current = address;
            if (current == null) return;
            di<ContactPageManager>().setPreferredAddress(
              isPreferred == true ? current : null,
            );
          },
        ),
      ],
    );
  }
}
