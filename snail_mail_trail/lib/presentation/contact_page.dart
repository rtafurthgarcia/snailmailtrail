import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager.dart';
import 'package:watch_it/watch_it.dart';

class ContactPage extends WatchingStatefulWidget {
  final int? contactId;

  const ContactPage({super.key, this.contactId});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  bool _hasBeenEdited = false;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      di<ContactsManager>().loadContactFromIdCommand.run(widget.contactId);
      di<ContactsManager>().loadContactFromIdCommand.value;
    });

    //final middleName = watchValue((ContactsManager m) => m.loadContactFromIdCommand.value?.middleName);

    return MaterialApp(
      home: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: "Back",
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            title: super.widget.contact != null
                ? Text("Edit Contact")
                : Text("New Contact"),
            actions: [
              IconButton(
                icon: const Icon(Icons.save),
                tooltip: "Save contact",
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                tooltip: "Delete contact",
                onPressed: () {},
              ),
            ],
          ),
          body: Center(
            child: SizedBox(
              width: 800,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    FormBuilder(
                      autovalidateMode: .always,
                      key: _formKey,
                      child: Column(
                        children: [
                          FormBuilderTextField(
                            onSaved: (value) {},
                            decoration: InputDecoration(
                              labelText: "First name",
                            ),
                            name: 'firstName',
                          ),
                          FormBuilderTextField(
                            onSaved: (value) {},
                            decoration: InputDecoration(labelText: "Last name"),
                            name: 'lastName',
                          ),
                          FormBuilderCheckbox(
                            onSaved: (value) {},
                            title: Text("Is me"),
                            name: 'isMe',
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {},
                            label: Text("Add address"),
                            icon: Icon(Icons.add),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              widget.contact?.dateOfBirth = DateTime.now();
                            },
                            label: Text("Add birthday"),
                            icon: Icon(Icons.add),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              widget.contact?.middleName = "";
                            },
                            label: Text("Add middle name"),
                            icon: Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
