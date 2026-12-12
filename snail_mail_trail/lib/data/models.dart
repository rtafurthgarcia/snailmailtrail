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

  @Property(signed: false)
  double? cost;

  final type = ToOne<MailType>();

  final tags = ToMany<Tag>();

  @Backlink('fromMail')
  final photos = ToMany<Photo>();

  final sender = ToOne<AddressOfContact>();
  final receiver = ToOne<AddressOfContact>();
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
  late bool isMe;
}

@Entity()
class Address {
  @Id()
  int id = 0;

  String? line;
  String? lineOptional; 
  String? zipCode;
  String? city;
  String? stateProvinceCanton;
  String? country;
}

@Entity()
class AddressOfContact {
  @Id()
  int id = 0;

  final contact = ToOne<Contact>();
  final address = ToOne<Address>();
  bool latest = true;

  @Property(type: PropertyType.date)
  DateTime? since;
  @Property(type: PropertyType.date)
  DateTime? until;
}