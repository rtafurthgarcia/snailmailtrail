import 'package:command_it/command_it.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository.dart';
import 'package:snail_mail_trail/domain/services/contact_manager.dart';

class ContactManagerImpl implements ContactManager {
  final ContactRepository _repository;

  ContactManagerImpl(this._repository);

  @override
  late final loadContactsCommand = Command.createAsyncNoParam<List<Contact>>(
    () async => await _repository.getContacts(),
    initialValue: List<Contact>.empty(),
  );
}
