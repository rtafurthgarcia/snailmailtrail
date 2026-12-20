import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/address_widget_manager.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:watch_it/watch_it.dart';
import 'dart:io' show Platform;

class AddressOfWidget extends WatchingWidget {
  const AddressOfWidget({super.key, required this.addressOfContact});

  final AddressOfContact? addressOfContact;

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      if (addressOfContact != null) {
        di<AddressWidgetManager>().loadAddressFromContactIdCommand.run(
          addressOfContact,
        );
      }
    });

    final isLoading = watchValue(
      (ContactPageManager m) => m.loadContactFromIdCommand.isRunning,
    );
    final street = watchValue((AddressWidgetManager m) => m.street);
    final city = watchValue((AddressWidgetManager m) => m.city);
    final state = watchValue((AddressWidgetManager m) => m.state);
    final postalCode = watchValue((AddressWidgetManager m) => m.postalCode);
    final country = watchValue((AddressWidgetManager m) => m.country); 
    final isoCountryCode = watchValue((AddressWidgetManager m) => m.isoCountryCode);
    final subAdministrativeArea = watchValue((AddressWidgetManager m) => m.subAdministrativeArea);
    final subLocality = watchValue((AddressWidgetManager m) => m.subLocality);
    final poBox = watchValue((AddressWidgetManager m) => m.poBox);
    final neighborhood = watchValue((AddressWidgetManager m) => m.neighborhood);

    return isLoading ? CircularProgressIndicator() : Column(
      children: [
        FormBuilderTextField(
          key: const Key('address_label'),
          name: 'label',
          initialValue: addressOfContact?.label,
          decoration: InputDecoration(labelText: "Label"),
          onChanged: (value) {
            if (addressOfContact != null) {
              addressOfContact!.label = value ?? '';
            }
          },
          validator: (value) {
            final labelText = value?.trim() ?? '';
            if (labelText.isEmpty) {
              return 'Label is required';
            }
            final isDuplicate = di<ContactPageManager>().addresses.any(
              (a) =>
                  !identical(a, addressOfContact) &&
                  a.label.trim().toLowerCase() == labelText.toLowerCase(),
            );
            return isDuplicate ? 'Labels must be unique' : null;
          },
        ),
        
        FormBuilderTextField(
          key: const Key('address_street'),
          decoration: InputDecoration(labelText: "Street"),
          name: 'street',
          initialValue: street ?? "",
          validator: FormBuilderValidators.required(),
        ),
        FormBuilderTextField(
          key: const Key('address_city'),
          decoration: InputDecoration(labelText: "City"),
          name: 'city',
          initialValue: city ?? "",
        ),
        FormBuilderTextField(
          key: const Key('address_state'),
          decoration: InputDecoration(labelText: "State"),
          name: 'state',
          initialValue: state ?? "",
        ),
        FormBuilderTextField(
          key: const Key('address_postalCode'),
          decoration: InputDecoration(labelText: "Postal code"),
          name: 'postalCode',
          initialValue: postalCode ?? "",
          validator: FormBuilderValidators.required(),
        ),
        FormBuilderTextField(
          key: const Key('address_country'),
          decoration: InputDecoration(labelText: "Country"),
          name: 'country',
          initialValue: country ?? "",
          validator: FormBuilderValidators.required()
        ),
    
        if (Platform.isIOS)
          FormBuilderTextField(
            key: const Key('address_isoCountryCode'),
            name: 'isoCountryCode',
            initialValue: isoCountryCode,
            decoration: InputDecoration(labelText: "ISO Country Code"),
          ),
        if (Platform.isIOS) 
          FormBuilderTextField(
            key: const Key('address_subAdministrativeArea'),
            name: 'subAdministrativeArea',
            initialValue: subAdministrativeArea,
            decoration: InputDecoration(labelText: "Sub administrative area"),
          ),
        if (Platform.isIOS)
          FormBuilderTextField(
              key: const Key('address_subLocality'),
              name: 'subLocality',
              initialValue: subLocality,
              decoration: InputDecoration(labelText: "Sub locality"),
          ),
        if (Platform.isAndroid)
          FormBuilderTextField(
            key: const Key('address_poBox'),
            name: 'poBox',
            initialValue: poBox,
            decoration: InputDecoration(labelText: "PO Box"),
          ),
        if (Platform.isAndroid)
          FormBuilderTextField(
            key: const Key('address_neighborhood'),
            name: 'neighborhood',
            initialValue: neighborhood,
            decoration: InputDecoration(labelText: "Neighborhood"),
          ),
        
        FormBuilderCheckbox(
          key: const Key('address_preferred'),
          name: 'preferred',
          title: Text("Preferred address"),
          initialValue: addressOfContact?.preferred ?? false,
          onChanged: (isPreferred) {
            final address = addressOfContact;
            if (address == null) return;
            di<ContactPageManager>().setPreferredAddress(
              isPreferred == true ? address : null,
            );
          },
        ),
      ],
    );
  }
}
