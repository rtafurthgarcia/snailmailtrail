import 'package:command_it/command_it.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager.dart';

class ContactsManagerImpl implements ContactsManager {
  final ContactsRepository _repository;

  ContactsManagerImpl(this._repository);

  @override
  late final loadContactsCommand = Command.createAsyncNoParam<List<Contact>>(
    () async => await _repository.getContacts(),
    initialValue: List<Contact>.empty(),
  );

  @override
  late final loadContactFromIdCommand = Command.createAsync<int, Contact?>(
    (id) async => await _repository.getContact(id),
    initialValue: null
  );
}
