import 'package:flutter/widgets.dart';
import 'package:snail_mail_trail/data/other.dart';
import 'package:snail_mail_trail/domain/managers/import_contacts_manager.dart';

class ImportContactsManagerImpl implements ImportContactsManager {
  
  @override
  final step = ValueNotifier<ImportStep>(ImportStep.choice);
  @override
  final choice = ValueNotifier<ImportChoice?>(null);
}