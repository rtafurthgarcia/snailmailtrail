import 'dart:io';

import 'package:flutter_contacts/flutter_contacts.dart' as f_c;
import 'package:snail_mail_trail/data/exceptions.dart';
import 'package:snail_mail_trail/data/models.dart';

class ImportExportService {
  static Contact _convertImport(f_c.Contact contactToImport) {
    final importedContact = Contact()
      ..firstName = contactToImport.name?.first
      ..lastName = contactToImport.name?.last
      ..middleName = contactToImport.name?.middle
      ..dateOfBirth =
          contactToImport.events.where((e) => e.year != null).firstOrNull !=
              null
          ? DateTime(
              contactToImport.events.first.year!,
              contactToImport.events.first.month,
              contactToImport.events.first.day,
            )
          : null;
    if (importedContact.addresses.isNotEmpty) {
      importedContact.addresses.setAll(
        0,
        contactToImport.addresses.map((address) {
          final importedAddress = Address()
            ..street = address.street
            ..city = address.city
            ..state = address.state
            ..postalCode = address.postalCode
            ..country = address.country
            ..label = address.label.label.name == ""
                ? address.label.customLabel
                : address.label.label.name;

          if (Platform.isAndroid) {
            importedAddress
              ..poBox = address.poBox
              ..neighborhood = address.neighborhood;
          }

          if (Platform.isIOS && Platform.isMacOS) {
            importedAddress
              ..subAdministrativeArea = address.subAdministrativeArea
              ..subLocality = address.subLocality;
          }

          return importedAddress;
        }),
      );
    }

    return importedContact;
  }

  static Future<List<Contact>> importLocalContacts() async {
    if (!(Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      throw UnsupportedError(
        'Local contacts import is not supported on this platform.',
      );
    }

    // Request permissions
    final status = await f_c.FlutterContacts.permissions.request(
      f_c.PermissionType.read,
    );
    if (status != f_c.PermissionStatus.granted) {
      throw PermissionDeniedException(status.name);
    }

    List<f_c.Contact> contacts = await f_c.FlutterContacts.getAll(
      properties: f_c.ContactProperties.allProperties,
    );
    return contacts.map(_convertImport).toList();
  }

  static Future<List<Contact>> importVCFFile(String filePath) async {
    final file = File(filePath);
    final fileContent = await file.readAsString();
    List<f_c.Contact> contacts = f_c.FlutterContacts.vCard.import(fileContent);
    return contacts.map(_convertImport).toList();
  }
}
