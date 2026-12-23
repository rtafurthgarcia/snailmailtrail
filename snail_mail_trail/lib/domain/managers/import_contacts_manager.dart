import 'package:flutter/widgets.dart';
import 'package:snail_mail_trail/data/other.dart';

abstract class ImportContactsManager {
  ValueNotifier<ImportStep> get step;
  ValueNotifier<ImportChoice?> get choice;
}
