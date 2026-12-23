import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/exceptions.dart';
import 'package:snail_mail_trail/data/models.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager.dart';
import 'package:snail_mail_trail/domain/managers/contact_page_manager_impl.dart';
import 'package:snail_mail_trail/domain/repositories/contacts_repository_impl.dart';
import 'package:snail_mail_trail/presentation/widgets/address_widget.dart';
import 'package:watch_it/watch_it.dart';

class ContactPage extends WatchingStatefulWidget {
  final int? contactId;

  const ContactPage({super.key, this.contactId});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _dateOfBirthFocusNode = FocusNode();
  final _middleNameFocusNode = FocusNode();
  final _newAddressFocusNode = FocusNode();

  final _formKey = GlobalKey<FormBuilderState>();

  @override
  void dispose() {
    // Clean up the focus node when the Form is disposed.
    _dateOfBirthFocusNode.dispose();
    _middleNameFocusNode.dispose();
    //_newAddressFocusNode.dispose();

    super.dispose();
  }

  String? _validateName() {
    final formState = _formKey.currentState;
    final firstName = formState?.fields['firstName']?.value as String?;
    final lastName = formState?.fields['lastName']?.value as String?;
    final hasFirstName = firstName != null && firstName.trim().isNotEmpty;
    final hasLastName = lastName != null && lastName.trim().isNotEmpty;
    if (!hasFirstName && !hasLastName) {
      return 'Enter a first name, last name, or both';
    }
    return null;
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

    registerUpdateErrorHandler();
    registerDeleteErrorHandler();

    return MaterialApp(
      home: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: "Back",
              onPressed: () async {
                if (di<ContactPageManager>().formModified.value) {
                  await showAdaptiveDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog.adaptive(
                        title: const Text('Discard modifications?'),
                        content: const Text(
                          "All modifications here will be lost.",
                        ),
                        actions: <Widget>[
                          TextButton(
                            style: TextButton.styleFrom(
                              textStyle: Theme.of(context).textTheme.labelLarge,
                            ),
                            child: const Text('Cancel'),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              textStyle: Theme.of(context).textTheme.labelLarge,
                            ),
                            child: const Text('Discard'),
                            onPressed: () {
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                            },
                          ),
                        ],
                      );
                    },
                  );
                } else {
                  Navigator.of(context).pop();
                }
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
                onPressed: () {
                  di<ContactPageManager>().deleteContactCommand.run();
                  Navigator.of(context).pop();
                },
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

  void registerUpdateErrorHandler() {
    registerHandler(
      select: (ContactPageManager m) => m.updateContactCommand.errors,
      handler: (context, error, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            showCloseIcon: true,
            content: Text(
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              "Failed to save contact details: $error",
            ),
            action: SnackBarAction(
              label: "Retry",
              onPressed: () {
                di<ContactPageManager>().updateContactCommand.run();
              },
            ),
          ),
        );
      },
    );
  }

  void registerDeleteErrorHandler() {
    registerHandler(
      select: (ContactPageManager m) => m.deleteContactCommand.errors,
      handler: (context, error, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            showCloseIcon: true,
            content: Text(
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              "Failed to delete contact: $error",
            ),
            action: error is StillLinkedMailException
                ? SnackBarAction(
                    label: "What mail(s)?",
                    onPressed: () {
                      //di<ContactPageManager>().deleteContactCommand.run();
                      throw UnimplementedError();
                    },
                  )
                : null,
          ),
        );
      },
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
                  di<ContactPageManager>().formModified.value = true;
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
                      validator: (_) => _validateName(),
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
                        focusNode: _middleNameFocusNode,
                        decoration: InputDecoration(
                          labelText: 'Middle name',
                          suffix: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              di.get<ContactPageManager>().middleName.value =
                                  null;
                              di<ContactPageManager>().formModified.value =
                                  true;
                            },
                          ),
                        ),
                      ),
                    FormBuilderTextField(
                      key: const Key('contact_lastName'),
                      decoration: InputDecoration(labelText: "Last name"),
                      name: 'lastName',
                      initialValue: lastName ?? "",
                      validator: (_) => _validateName(),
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
                              di<ContactPageManager>().formModified.value =
                                  true;
                            },
                          ),
                        ),
                        name: 'dateOfBirth',
                        lastDate: DateTime.now(),
                        initialValue: dateOfBirth,
                        focusNode: _dateOfBirthFocusNode,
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
                            di<ContactPageManager>().addAddressCommand.run();
                            FocusScope.of(context).requestFocus(_newAddressFocusNode);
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
                        di<ContactPageManager>().formModified.value = true;
                        FocusScope.of(context).requestFocus(_dateOfBirthFocusNode);
                      },
                      label: Text("Add birthday"),
                      icon: Icon(Icons.add),
                    ),
                  if (middleName == null)
                    ElevatedButton.icon(
                      onPressed: () {
                        di.get<ContactPageManager>().middleName.value = "";
                        di<ContactPageManager>().formModified.value = true;
                        FocusScope.of(context).requestFocus(_middleNameFocusNode);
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
