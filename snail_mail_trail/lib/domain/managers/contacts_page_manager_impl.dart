import 'package:command_it/command_it.dart';
import 'package:flutter/widgets.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager.dart';

class ContactsPageManagerImpl implements ContactsPageManager {
  final ContactsRepository _repository;

  ContactsPageManagerImpl(this._repository);

  @override
  final searchKeywords = ValueNotifier<String>("");

  @override
  final importedOnly = ValueNotifier<bool>(false);

  @override
  late final loadContactsCommand = Command.createAsyncNoParam<List<Contact>>(
    () async => await _repository.searchContacts(searchKeywords.value, importedOnly.value),
    initialValue: List<Contact>.empty(),
  );
}
