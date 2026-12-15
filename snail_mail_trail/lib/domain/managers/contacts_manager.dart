import 'package:command_it/command_it.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';

abstract class ContactsManager {
  Command<void, List<Contact>> get loadContactsCommand;
  Command<int, Contact?> get loadContactFromIdCommand;
}