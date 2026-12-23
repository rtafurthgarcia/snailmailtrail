import 'package:command_it/command_it.dart';
import 'package:flutter/widgets.dart';
import 'package:snail_mail_trail/data/models.dart';

abstract class ContactsPageManager {
  ValueNotifier<String> get searchKeywords;
  ValueNotifier<bool> get importedOnly;
  Command<void, List<Contact>> get loadContactsCommand;
}