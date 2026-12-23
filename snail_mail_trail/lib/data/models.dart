import 'package:objectbox/objectbox.dart';

@Entity()
class Mail {
  @Id()
  int id = 0;

  @Index()
  String? object;

  @Index()
  String? body;

  @Property(type: PropertyType.date)
  DateTime? receivedOrSentAt;

  double? cost;

  final type = ToOne<MailType>();
  final tags = ToMany<Tag>();

  @Backlink('fromMail')
  final photos = ToMany<Photo>();

  final sender = ToOne<Address>();
  final receiver = ToOne<Address>();
}

@Entity()
class MailType {
  @Id()
  int id = 0;

  @Unique()
  late String name;
  @Backlink('type')
  final ofType = ToMany<Mail>();
}

@Entity()
class Photo {
  @Id()
  int id = 0;

  int pageNumber = 1;
  @Property(type: PropertyType.date)
  DateTime addedOn = DateTime.now();
  String? uri;
  String? parsedContent;
  String? metadata;
  String? ocrEngine;

  final fromMail = ToOne<Mail>();
  final type = ToOne<PhotoType>();
}

@Entity() 
class PhotoType {
  @Id()
  int id = 0;

  @Unique()
  String? name;

  @Backlink('type')
  final ofType = ToMany<Photo>();
}

@Entity()
class Tag {
  @Id()
  int id = 0;

  @Unique()
  String? value;

  @Backlink('tags')
  final mails = ToMany<Mail>();
}

@Entity() 
class Contact {
  @Id()
  int id = 0;

  @Index()
  String? firstName;

  @Index()
  String? middleName;

  @Index()
  String? lastName;

  @Property(type: PropertyType.date)
  DateTime? dateOfBirth;
  bool isMe = false;

  @Backlink('contact')
  final addresses = ToMany<Address>();
  final preferedAddress = ToOne<Address>();

  bool isImported = false;
}

@Entity()
class Address {
  @Id()
  int id = 0;

  String? label;

  /// Formatted address string.
  String? formatted;

  /// Street address.
  String? street;

  /// City.
  String? city;

  /// State or province.
  String? state;

  /// Postal or ZIP code.
  String? postalCode;

  /// Country name.
  String? country;

  /// Sub-administrative area (iOS only, e.g., county).
  String? subAdministrativeArea;

  /// Sub-locality (iOS only, e.g., neighborhood or district).
  String? subLocality;

  /// P.O. Box (Android only, e.g., "PO Box 123").
  String? poBox;

  /// Neighborhood (Android only, e.g., "Greenwich Village").
  String? neighborhood;

  final contact = ToOne<Contact>();
}

class RelatedMails {
  final int contactId;
  final List<Mail> received;
  final List<Mail> sent;

  const RelatedMails({required this.contactId, required this.received, required this.sent});
}