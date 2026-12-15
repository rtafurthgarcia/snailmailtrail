import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';

abstract class ContactPageManager {

  ValueNotifier<DateTime?> get dateOfBirth;
  ValueNotifier<String?> get firstName;
  ValueNotifier<int> get id;
  ValueNotifier<bool> get isMe;
  ValueNotifier<String?> get lastName;
  ValueNotifier<String?> get middleName;

  void fromContact(Contact contact);
  Future<void> updateContact();
}