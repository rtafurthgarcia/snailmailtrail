import 'dart:io' show Platform;

import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:watch_it/watch_it.dart';

class AddressWidget extends StatelessWidget {
  const AddressWidget({
    super.key,
    required this._address,
    required this._namePrefix,
  });

  final Address _address;
  final String _namePrefix;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .end,
      verticalDirection: .up,
      spacing: 24,
      mainAxisAlignment: .center,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              FormBuilderTextField(
                key: const Key('address_label'),
                name: '${_namePrefix}_label',
                initialValue: _address.label,
                decoration: const InputDecoration(labelText: "Label"),
                onChanged: (value) {
                  _address.label = value ?? 'Home';
                },
                validator: (value) {
                  final labelText = value?.trim() ?? '';
                  if (labelText.isEmpty) {
                    return 'Label is required';
                  }
                  final isDuplicate = di<ContactPageManager>().addresses.any(
                    (a) =>
                        !identical(a, _address) &&
                        (a.label).trim().toLowerCase() ==
                            labelText.toLowerCase(),
                  );
                  return isDuplicate ? 'Labels must be unique' : null;
                },
              ),

              FormBuilderTextField(
                key: const Key('address_street'),
                decoration: const InputDecoration(labelText: "Street"),
                name: '${_namePrefix}_street',
                initialValue: _address.street ?? "",
                onChanged: (value) {
                  _address.street = value ?? '';
                },
              ),
              FormBuilderTextField(
                key: const Key('address_city'),
                decoration: const InputDecoration(labelText: "City"),
                name: '${_namePrefix}_city',
                initialValue: _address.city ?? "",
                onChanged: (value) {
                  _address.city = value ?? '';
                },
              ),
              FormBuilderTextField(
                key: const Key('address_state'),
                decoration: const InputDecoration(labelText: "State"),
                name: '${_namePrefix}_state',
                initialValue: _address.state ?? "",
                onChanged: (value) {
                  _address.state = value ?? '';
                },
              ),
              FormBuilderTextField(
                key: const Key('address_postalCode'),
                decoration: const InputDecoration(labelText: "Postal code"),
                name: '${_namePrefix}_postalCode',
                initialValue: _address.postalCode ?? "",
                onChanged: (value) {
                  _address.postalCode = value ?? '';
                },
              ),
              FormBuilderTextField(
                key: const Key('address_country'),
                decoration: const InputDecoration(labelText: "Country"),
                name: '${_namePrefix}_country',
                initialValue: _address.country ?? "",
                onChanged: (value) {
                  _address.country = value ?? '';
                },
              ),

              if (Platform.isIOS)
                FormBuilderTextField(
                  key: const Key('address_isoCountryCode'),
                  name: '${_namePrefix}_isoCountryCode',
                  initialValue: _address.isoCountryCode,
                  decoration: const InputDecoration(
                    labelText: "ISO Country Code",
                  ),
                  onChanged: (value) {
                    _address.isoCountryCode = value ?? '';
                  },
                ),
              if (Platform.isIOS)
                FormBuilderTextField(
                  key: const Key('address_subAdministrativeArea'),
                  name: '${_namePrefix}_subAdministrativeArea',
                  initialValue: _address.subAdministrativeArea,
                  decoration: const InputDecoration(
                    labelText: "Sub administrative area",
                  ),
                  onChanged: (value) {
                    _address.subAdministrativeArea = value ?? '';
                  },
                ),
              if (Platform.isIOS)
                FormBuilderTextField(
                  key: const Key('address_subLocality'),
                  name: '${_namePrefix}_subLocality',
                  initialValue: _address.subLocality,
                  decoration: const InputDecoration(labelText: "Sub locality"),
                  onChanged: (value) {
                    _address.subLocality = value ?? '';
                  },
                ),
              if (Platform.isAndroid)
                FormBuilderTextField(
                  key: const Key('address_poBox'),
                  name: '${_namePrefix}_poBox',
                  initialValue: _address.poBox,
                  decoration: const InputDecoration(labelText: "PO Box"),
                  onChanged: (value) {
                    _address.poBox = value ?? '';
                  },
                ),
              if (Platform.isAndroid)
                FormBuilderTextField(
                  key: const Key('address_neighborhood'),
                  name: '${_namePrefix}_neighborhood',
                  initialValue: _address.neighborhood,
                  decoration: const InputDecoration(labelText: "Neighborhood"),
                  onChanged: (value) {
                    _address.neighborhood = value ?? '';
                  },
                ),

              FormBuilderCheckbox(
                key: const Key('address_preferred'),
                name: '${_namePrefix}_preferred',
                title: const Text("Preferred address"),
                initialValue: di<ContactPageManager>().isPreferred(_address),
                onChanged: (isPreferred) {
                  final current = _address;
                  di<ContactPageManager>().setPreferredAddress(
                    isPreferred == true ? current : null,
                  );
                },
              ),
            ],
          ),
        ),
        IconButton.outlined(
          color: Theme.of(context).colorScheme.error,
          onPressed: () => di
              .get<ContactPageManager>()
              .deleteAddressCommand
              .run(_address.id),
          icon: Icon(Icons.delete_forever_outlined),
        ),
      ],
    );
  }
}
