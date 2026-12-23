import 'package:app_bar_search/app_bar_search.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/dependencies.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager.dart';
import 'package:snail_mail_trail/presentation/contact_page.dart';
import 'package:snail_mail_trail/presentation/contacts_page.dart';
import 'package:snail_mail_trail/presentation/import_contacts_page.dart';
import 'package:snail_mail_trail/presentation/mails_page.dart';
import 'package:watch_it/watch_it.dart';

void main() async {
  // This is required so ObjectBox can get the application directory
  // to store the database in.
  WidgetsFlutterBinding.ensureInitialized();
  registerDependencies();

  runApp(
    MaterialApp(
      home: const MainApp(),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        // app_bar_search still reads MaterialLocalizations from the deprecated
        // package:flutter/material.dart, so those localizations must be
        // provided in addition to the material_ui ones.
        // ignore: deprecated_member_use
        flutter_l10n.GlobalMaterialLocalizations.delegate,
      ],
      navigatorObservers: [di.get<RouteObserver>()],
    ),
  );
}

enum NavigationItem { mailsItem, contactsItem }

enum PopUpItem { importContactsItem, importDataItem, exportDataItem }

class MainApp extends WatchingStatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    final selectedNavigationItemNotifier = createOnce(
      () => ValueNotifier(NavigationItem.mailsItem),
    );
    final selectedNavigationItem = watch(selectedNavigationItemNotifier).value;
    final selectedPopupItemNotifier = createOnce(
      () => ValueNotifier<PopUpItem?>(null),
    );
    final selectedPopupItem = watch(selectedPopupItemNotifier).value;

    var actions = List<Widget>.empty(growable: true);
    switch (selectedNavigationItem) {
      case NavigationItem.mailsItem:
        actions = [
          IconButton(
            onPressed: () => {},
            tooltip: "Register mail from a photo",
            icon: Icon(Icons.add_a_photo),
          ),
          IconButton(
            tooltip: "Register mail manually",
            onPressed: () => {},
            icon: Icon(Icons.library_add),
          ),
          IconButton(
            onPressed: () => {},
            tooltip: "Plan next mail",
            icon: Icon(Icons.more_time),
          ),
          PopupMenuButton(
            initialValue: selectedPopupItem,
            onSelected: (value) => selectedPopupItemNotifier.value = value,
            itemBuilder: (BuildContext context) => <PopupMenuEntry<PopUpItem>>[
              const PopupMenuItem<PopUpItem>(
                value: PopUpItem.exportDataItem,
                child: Text('Export data to a .json file'),
              ),
              const PopupMenuItem<PopUpItem>(
                value: PopUpItem.importDataItem,
                child: Text('Import data from a .json file'),
              ),
            ],
          ),
        ];
      default:
        actions = [
          IconButton(
            tooltip: "Add a new contact",
            onPressed: () => {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (context) => ContactPage())),
            },
            icon: Icon(Icons.library_add),
          ),
          PopupMenuButton(
            initialValue: selectedPopupItem,
            onSelected: (value) {
              selectedPopupItemNotifier.value = value;
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (context) => ImportContactsPage()));
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<PopUpItem>>[
              const PopupMenuItem<PopUpItem>(
                value: PopUpItem.importContactsItem,
                child: Text('Import contacts'),
              ),
            ],
          ),
        ];
    }

    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: false,
        appBar: AppBarSearch(
          title: "Who?",
          design: AppBarSearchDesign.pill,
          actions: actions,
          onChanged: (value) {
            if (selectedNavigationItemNotifier.value== NavigationItem.contactsItem) {
              di<ContactsPageManager>().searchKeywords.value = value;
              di<ContactsPageManager>().loadContactsCommand.run();
            }
          },
          onClear: () {
            if (selectedNavigationItemNotifier.value== NavigationItem.contactsItem) {
              di<ContactsPageManager>().searchKeywords.value = "";
              di<ContactsPageManager>().loadContactsCommand.run();
            }
          },
        ),

        body: buildBody(context, selectedNavigationItem),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedNavigationItem.index,
          onDestinationSelected: (int index) {
            selectedNavigationItemNotifier.value = NavigationItem.values[index];
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.mail_sharp),
              label: 'Mails',
              key: Key("NVMails"),
            ),
            NavigationDestination(
              icon: Icon(Icons.contact_mail_sharp),
              label: 'Contacts',
              key: Key("NVContacts"),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBody(
    BuildContext context,
    NavigationItem selectedNavigationItem,
  ) {
    final ready = allReady(
      onError: (_, error) {
        // Handle initialization errors
        // Without onError, exceptions would be thrown!
        showDialog(
          context: context,
          builder: (BuildContext c) => AlertDialog(
            title: const Text('Error'),
            content: Text(error.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(c).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
    );

    if (!ready) {
      return Center(child: CircularProgressIndicator());
    }

    return selectedNavigationItem == NavigationItem.mailsItem
        ? MailsPage()
        : ContactsPage();
  }
}
