import 'package:snail_mail_trail/data/models.dart';

class RelatedMails {
  final int contactId;
  final List<Mail> received;
  final List<Mail> sent;

  const RelatedMails({required this.contactId, required this.received, required this.sent});
}

enum ImportStep {
  unknown,
  choice,
  loading,
  done
}

enum ImportChoice {
  byLocalContactBook,
  byVCF
}