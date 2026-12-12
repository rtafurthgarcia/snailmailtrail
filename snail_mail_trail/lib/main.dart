import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/dependencies.dart';
import 'package:snail_mail_trail/presentation/contacts_page.dart';
import 'package:snail_mail_trail/presentation/mails_page.dart';

void main() async {
  // This is required so ObjectBox can get the application directory
  // to store the database in.
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();

  runApp(const MainApp());
}

enum NavigationItem { mailsItem, contactsItem }

enum PopUpItem { importContactsItem, importDataItem, exportDataItem }

class MainApp extends StatefulWidget {

  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  var _selectedNavigationItem = NavigationItem.mailsItem;
  PopUpItem? _selectedPopupItem;

  @override
  Widget build(BuildContext context) {
    var actions = List<Widget>.empty(growable: true);
    switch (_selectedNavigationItem) {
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
            initialValue: _selectedPopupItem,
            onSelected: (value) => {
              setState(() {
                _selectedPopupItem = value;
              }),
            },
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
            onPressed: () => {},
            icon: Icon(Icons.library_add),
          ),
          PopupMenuButton(
            initialValue: _selectedPopupItem,
            onSelected: (value) => {
              setState(() {
                _selectedPopupItem = value;
              }),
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

    return MaterialApp(
      home: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            titleSpacing: 8.0,
            title: _selectedNavigationItem == NavigationItem.mailsItem
                ? null
                : ContactsSearchBar(),
            actions: actions,
          ),
          body: _selectedNavigationItem == NavigationItem.mailsItem
              ? MailsPage()
              : ContactsPage(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedNavigationItem.index,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedNavigationItem = NavigationItem.values[index];
              });
            },
            destinations: [
              NavigationDestination(icon: Icon(Icons.mail_sharp), label: 'Mails', key: Key("NVMails"),),
              NavigationDestination(
                icon: Icon(Icons.contact_mail_sharp),
                label: 'Contacts',
                key: Key("NVContacts")
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContactsSearchBar extends StatefulWidget {
  const new({super.key});

  @override
  State<ContactsSearchBar> createState() => _ContactsSearchBarState();
}

class _ContactsSearchBarState extends State<ContactsSearchBar> {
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
              children: [const Icon(Icons.search), const Text("Search contacts")],
            ),
          ),
        );
      },
      suggestionsBuilder: (BuildContext context, SearchController controller) {
        return List<ListTile>.generate(5, (int index) {
          final String item = 'item $index';
          return ListTile(
            title: Text(item),
            onTap: () {
              setState(() {
                controller.closeView(item);
              });
            },
          );
        });
      },
    );
  }
}
