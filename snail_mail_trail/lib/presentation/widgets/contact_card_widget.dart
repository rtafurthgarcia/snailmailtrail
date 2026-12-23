import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/presentation/contact_page.dart';
import 'package:watch_it/watch_it.dart';

class ContactCard extends WatchingWidget {
  ContactCard({super.key, required this._contact});
  final Contact _contact;

  @override
  Widget build(BuildContext context) {
    final _isHovering = createOnce(() => ValueNotifier(false));
    
    final isHovering = watch(_isHovering).value;

    return InkWell(
      onTap: () => {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ContactPage(contactId: _contact.id),
          ),
        ),
      },
      onHover: (hovering) {
        _isHovering.value = hovering;
      },
      borderRadius: BorderRadius.circular(16),
      hoverColor: Theme.of(context).cardColor,
      focusColor: Theme.of(context).hoverColor,
      child: Card.filled(
        key: Key("c${_contact.id}"),

        color: isHovering
            ? Theme.of(context).hoverColor
            : Theme.of(context).cardColor,
        child: ListTile(
          leading: Icon(Icons.person),
          title: Text(
            "${_contact.firstName} ${_contact.lastName}${_contact.isMe ? " (me)" : ""}",
          ),
          subtitle: Text(
            _contact.dateOfBirth != null
                ? DateFormat.yMMMMd().format(_contact.dateOfBirth!)
                : "",
          ),
        ),
      ),
    );
  }
}
