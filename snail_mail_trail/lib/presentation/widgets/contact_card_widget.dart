import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/presentation/contact_page.dart';
import 'package:text_highlight_codespark/text_highlight_codespark.dart';
import 'package:watch_it/watch_it.dart';

class ContactCard extends WatchingWidget {
  ContactCard({super.key, required this._contact, required String keywords})
    : _keywords = keywords.isNotEmpty ? keywords.split(" ") : [];

  final Contact _contact;
  final List<String> _keywords;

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
          title: _keywords.isEmpty
              ?   Text(
                  "${_contact.firstName} ${_contact.lastName}${_contact.isMe ? " (me)" : ""}",
                )
              : HighlightText(
                  source:
                      "${_contact.firstName} ${_contact.lastName}${_contact.isMe ? " (me)" : ""}",
                  highlight: _keywords.length > 1
                      ? .multiple(_keywords)
                      : .single(_keywords.first),
                  matchedTextStyle: TextStyle(fontWeight: FontWeight.bold),
                ),
          subtitle: Row(
            spacing: 16,
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                _contact.dateOfBirth != null
                    ? DateFormat.yMMMMd().format(_contact.dateOfBirth!)
                    : "",
              ),
              if (_contact.isImported)
                Chip(
                  labelPadding: EdgeInsets.all(0),
                  label: const Text('Imported'),
                )
            ],
          ),
        ),
      ),
    );
  }
}
