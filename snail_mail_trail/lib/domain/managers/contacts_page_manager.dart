import 'package:command_it/command_it.dart';
import 'package:snail_mail_trail/data/models.dart';

abstract class ContactsPageManager {
  Command<void, List<Contact>> get loadContactsCommand;
}