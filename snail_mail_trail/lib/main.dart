import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/dependencies.dart';
import 'package:snail_mail_trail/presentation/contact_page.dart';
import 'package:snail_mail_trail/presentation/contacts_page.dart';
import 'package:snail_mail_trail/presentation/mails_page.dart';
import 'package:watch_it/watch_it.dart';

void main() async {
  // This is required so ObjectBox can get the application directory
  // to store the database in.
  WidgetsFlutterBinding.ensureInitialized();
  registerDependencies();

  runApp(MaterialApp(
    home: const MainApp(),
    navigatorObservers: [di.get<RouteObserver>()],
  ));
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
    final selectedNavigationItemNotifier =
        createOnce(() => ValueNotifier(NavigationItem.mailsItem));
    final selectedNavigationItem = watch(selectedNavigationItemNotifier).value;
    final selectedPopupItemNotifier =
        createOnce(() => ValueNotifier<PopUpItem?>(null));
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
              Navigator.of( context).push(
                MaterialPageRoute(
                  builder: (context) => ContactPage(),
                ),
              )
            },
            icon: Icon(Icons.library_add),
          ),
          PopupMenuButton(
            initialValue: selectedPopupItem,
            onSelected: (value) => selectedPopupItemNotifier.value = value,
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
        appBar: AppBar(
          titleSpacing: 8.0,
          title: selectedNavigationItem == NavigationItem.mailsItem
              ? null
              : ContactsSearchBar(),
          actions: actions,
        ),
        body: buildBody(context, selectedNavigationItem),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedNavigationItem.index,
          onDestinationSelected: (int index) {
            selectedNavigationItemNotifier.value =
                NavigationItem.values[index];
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

class ContactsSearchBar extends StatelessWidget {
  const ContactsSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SearchAnchor(
      builder: (BuildContext context, SearchController controller) {
        return Container(
          margin: EdgeInsets.only(top: 8, bottom: 8),
          child: SearchBar(
            controller: controller,
            elevation: const WidgetStatePropertyAll<double>(0),
            padding: const WidgetStatePropertyAll<EdgeInsets>(
              EdgeInsets.symmetric(horizontal: 16.0),
            ),
            onTap: () {
              controller.openView();
            },
            onChanged: (_) {
              controller.openView();
            },
            leading: Row(
              children: [
                const Icon(Icons.search),
                const Text("Search contacts"),
              ],
            ),
          ),
        );
      },
      suggestionsBuilder: (BuildContext context, SearchController controller) {
        return List<ListTile>.generate(5, (int index) {
          final String item = 'item $index';
          return ListTile(
            title: Text(item),
            onTap: () => controller.closeView(item),
          );
        });
      },
    );
  }
}
