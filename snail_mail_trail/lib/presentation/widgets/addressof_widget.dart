import 'package:flutter_form_builder/flutter_form_builder.dart';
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
    final preferred = watchValue((AddressWidgetManager m) => m.preferred);
    final label = watchValue((AddressWidgetManager m) => m.label);

    return isLoading ? CircularProgressIndicator() : Column(
      children: [
        FormBuilderTextField(
          name: 'label',
          initialValue: label,
          decoration: InputDecoration(labelText: "Label"),
        ),
        
        FormBuilderTextField(
          decoration: InputDecoration(labelText: "Street"),
          name: 'street',
          initialValue: street ?? "",
        ),
        FormBuilderTextField(
          decoration: InputDecoration(labelText: "City"),
          name: 'city',
          initialValue: city ?? "",
        ),
        FormBuilderTextField(
          decoration: InputDecoration(labelText: "State"),
          name: 'state',
          initialValue: state ?? "",
        ),
        FormBuilderTextField(
          decoration: InputDecoration(labelText: "Postal code"),
          name: 'postalCode',
          initialValue: postalCode ?? "",
        ),
        FormBuilderTextField(
          decoration: InputDecoration(labelText: "Country"),
          name: 'country',
          initialValue: country ?? "",
        ),
    
        if (Platform.isIOS)
          FormBuilderTextField(
            name: 'isoCountryCode',
            initialValue: isoCountryCode,
            decoration: InputDecoration(labelText: "ISO Country Code"),
          ),
        if (Platform.isIOS) 
          FormBuilderTextField(
            name: 'subAdministrativeArea',
            initialValue: subAdministrativeArea,
            decoration: InputDecoration(labelText: "Sub administrative area"),
          ),
        if (Platform.isIOS)
          FormBuilderTextField(
              name: 'subLocality',
              initialValue: subLocality,
              decoration: InputDecoration(labelText: "Sub locality"),
          ),
        if (Platform.isAndroid)
          FormBuilderTextField(
            name: 'poBox',
            initialValue: poBox,
            decoration: InputDecoration(labelText: "PO Box"),
          ),
        if (Platform.isAndroid)
          FormBuilderTextField(
            name: 'neighborhood',
            initialValue: neighborhood,
            decoration: InputDecoration(labelText: "Neighborhood"),
          ),
        
        FormBuilderCheckbox(
          name: 'preferred',
          title: Text("Preferred address"),
          initialValue: preferred,
        ),
      ],
    );
  }
}
