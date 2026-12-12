import 'package:command_it/command_it.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository.dart';

abstract class ContactManager {
  Command<int, List<Contact>> get loadContactsCommand;
}