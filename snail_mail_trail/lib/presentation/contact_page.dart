import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager_impl.dart';
import 'package:snail_mail_trail/presentation/widgets/address_widget.dart';
import 'package:watch_it/watch_it.dart';

class ContactPage extends WatchingStatefulWidget {
  final int? contactId;

  const ContactPage({super.key, this.contactId});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  bool _hasBeenEdited = false;

  final dateOfBirthFocusNode = FocusNode();
  final middleNameFocusNode = FocusNode();
  final newAddressFocusNode = FocusNode();

  final _formKey = GlobalKey<FormBuilderState>();

  @override
  void dispose() {
    // Clean up the focus node when the Form is disposed.
    dateOfBirthFocusNode.dispose();
    middleNameFocusNode.dispose();
    newAddressFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      // creates a scope when the widget mounts and automatically cleans it up on dispose:
      pushScope(
        init: (getIt) {
          getIt.registerSingleton<ContactPageManager>(
            ContactPageManagerImpl(di.get()),
          );
        },
      );
      di<ContactPageManager>().loadContactFromIdCommand.run(widget.contactId);
    });

    final isLoading = watchValue(
      (ContactPageManager m) => m.loadContactFromIdCommand.isRunning,
    );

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
            title: widget.contactId != null
                ? Text("Edit Contact")
                : Text("New Contact"),
            actions: [
              IconButton(
                key: const Key('contact_save'),
                icon: const Icon(Icons.save),
                tooltip: "Save contact",
                onPressed: () {
                  di<ContactPageManager>().formOk.value =
                      _formKey.currentState?.saveAndValidate() ?? false;
                  if (di<ContactPageManager>().formOk.value) {
                    di<ContactPageManager>().updateContactCommand.run();

                    Navigator.of(context).pop();
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                tooltip: "Delete contact",
                onPressed: () {},
              ),
            ],
          ),
          body: Center(
            child: isLoading ? CircularProgressIndicator() : buildform(),
          ),
        ),
      ),
    );
  }

  Widget buildform() {
    final firstName = watchValue((ContactPageManager m) => m.firstName);
    final lastName = watchValue((ContactPageManager m) => m.lastName);
    final middleName = watchValue((ContactPageManager m) => m.middleName);
    final dateOfBirth = watchValue((ContactPageManager m) => m.dateOfBirth);
    final isMe = watchValue((ContactPageManager m) => m.isMe);
    final isFormOk = watchValue((ContactPageManager m) => m.formOk);

    final addresses = watchValue((ContactPageManager m) => m.addresses);
    watchValue((ContactPageManager m) => m.preferredAddress);
    final List<ExpansionPanelRadio> adressesWidgets = addresses.map((
      Address address,
    ) {
      return ExpansionPanelRadio(
        headerBuilder: (context, isExpanded) {
          return isExpanded
              ? SizedBox.shrink()
              : ListTile(
                  title: Text(address.label ?? "To be defined!"),
                  subtitle: di<ContactPageManager>().isPreferred(address)
                      ? const Text("Preferred")
                      : null,
                );
        },
        value: address,
        body: AddressWidget(
          key: ValueKey("contact_address_${address.hashCode}"),
          address: address,
          namePrefix: 'address_${address.hashCode}',
          focusNode: address.id > 0 ? newAddressFocusNode : null,
        ),
      );
    }).toList();

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 800),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            spacing: 16.0,
            children: [
              FormBuilder(
                autovalidateMode: .onUserInteraction,
                onChanged: () {
                  di<ContactPageManager>().formOk.value = _formKey.currentState!
                      .validate();
                },
                key: _formKey,
                child: Column(
                  children: [
                    FormBuilderTextField(
                      key: const Key('contact_firstName'),
                      decoration: InputDecoration(labelText: "First name"),
                      name: 'firstName',
                      initialValue: firstName ?? "",
                      autofocus: true,
                      onChanged: (value) =>
                          di<ContactPageManager>().firstName.value = value,
                    ),
                    if (middleName != null)
                      FormBuilderTextField(
                        key: const Key('contact_middleName'),
                        name: 'middleName',
                        initialValue: middleName,
                        onChanged: (value) =>
                            di<ContactPageManager>().middleName.value = value,
                        focusNode: middleNameFocusNode,
                        decoration: InputDecoration(
                          labelText: 'Middle name',
                          suffix: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              di.get<ContactPageManager>().middleName.value =
                                  null;
                            },
                          ),
                        ),
                      ),
                    FormBuilderTextField(
                      key: const Key('contact_lastName'),
                      decoration: InputDecoration(labelText: "Last name"),
                      name: 'lastName',
                      initialValue: lastName ?? "",
                      onChanged: (value) =>
                          di<ContactPageManager>().lastName.value = value,
                    ),
                    if (dateOfBirth != null)
                      FormBuilderDateTimePicker(
                        key: const Key('contact_dateOfBirth'),
                        decoration: InputDecoration(
                          labelText: 'Date of birth',
                          suffix: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              di<ContactPageManager>().dateOfBirth.value = null;
                            },
                          ),
                        ),
                        name: 'dateOfBirth',
                        lastDate: DateTime.now(),
                        initialValue: dateOfBirth,
                        focusNode: dateOfBirthFocusNode,
                        onChanged: (value) =>
                            di<ContactPageManager>().dateOfBirth.value = value,
                        inputType: InputType.date,
                        validator: (value) {
                          if (value != null && value.isAfter(DateTime.now())) {
                            return 'Date of birth must be in the past';
                          }
                          return null;
                        },
                      ),

                    FormBuilderCheckbox(
                      key: const Key('contact_isMe'),
                      name: 'isMe',
                      title: Text("Is me"),
                      initialValue: isMe,
                      onChanged: (value) =>
                          di<ContactPageManager>().isMe.value = value ?? false,
                    ),
                    if (addresses.isNotEmpty)
                      ExpansionPanelList.radio(
                        initialOpenPanelValue: addresses
                            .where(
                              (element) =>
                                  element.label == null ||
                                  element.label!.isEmpty,
                            )
                            .lastOrNull,
                        children: adressesWidgets,
                      ),
                  ],
                ),
              ),
              Wrap(
                direction: Axis.horizontal,
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  ElevatedButton.icon(
                    onPressed: isFormOk
                        ? () {
                            di.get<ContactPageManager>().addresses.add(
                              Address(),
                            );
                            di<ContactPageManager>().formOk.value = false;

                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              newAddressFocusNode.requestFocus();
                            });
                          }
                        : null,
                    label: Text("Add address"),
                    icon: Icon(Icons.add),
                  ),
                  if (dateOfBirth == null)
                    ElevatedButton.icon(
                      onPressed: () {
                        di.get<ContactPageManager>().dateOfBirth.value =
                            DateTime.now();
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          dateOfBirthFocusNode.requestFocus();
                        });
                      },
                      label: Text("Add birthday"),
                      icon: Icon(Icons.add),
                    ),
                  if (middleName == null)
                    ElevatedButton.icon(
                      onPressed: () {
                        di.get<ContactPageManager>().middleName.value = "";
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          middleNameFocusNode.requestFocus();
                        });
                      },
                      label: Text("Add middle name"),
                      icon: Icon(Icons.add),
                    ),
                ],
              ),
            ],
          ),
        ),
      ), // ... -> add all the widgets in the list to the children of the Wrap
    );
  }
}
