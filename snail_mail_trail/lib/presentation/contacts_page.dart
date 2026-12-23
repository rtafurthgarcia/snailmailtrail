import 'package:alphabet_scroll_view/alphabet_scroll_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/domain/managers/contacts_page_manager.dart';
import 'package:snail_mail_trail/presentation/widgets/contact_card_widget.dart';
import 'package:watch_it/watch_it.dart';

class ContactsPage extends WatchingStatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> with RouteAware {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    di<RouteObserver>().subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    di<RouteObserver>().unsubscribe(this);
    super.dispose();
  }

  @override
  void didPop() {
    di<ContactsPageManager>().loadContactsCommand.run();
  }

  @override
  void didPopNext() async {
    await di<ContactsPageManager>().loadContactsCommand.runAsync();
  }

  void registerLoadErrorHandler() {
    registerHandler(
      select: (ContactsPageManager m) => m.loadContactsCommand.errors,
      handler: (context, error, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            showCloseIcon: true,
            content: Text(
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              "Failed to display contacts: $error",
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      di<ContactsPageManager>().loadContactsCommand.run();
    });

    registerLoadErrorHandler();
    final contacts = watchValue(
      (ContactsPageManager m) => m.loadContactsCommand,
    );
    final isLoading = watchValue(
      (ContactsPageManager m) => m.loadContactsCommand.isRunning,
    );
    final keywords = watchValue((ContactsPageManager m) => m.searchKeywords);
    final importsOnly = watchValue((ContactsPageManager m) => m.importedOnly);

    if (!isLoading) {
      return Column(
        crossAxisAlignment: .start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 200, 
              minWidth: 100
            ),
            child: CheckboxListTile.adaptive(
              title: const Text("Imports only"),
              value: importsOnly,
              tristate: false,
              onChanged: (bool? value) {
                di<ContactsPageManager>().importedOnly.value = !importsOnly;
                di<ContactsPageManager>().loadContactsCommand.run();
              }
            ),
          ),
          Expanded(
            child: AlphabetScrollView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: contacts.length,
              sectionHeaderBuilder: (context, letter) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Text(letter),
              ),
              stickyHeaders:
                  true, // default; give the header an opaque background
              itemBuilder: (BuildContext context, int index) {
                return ContactCard(
                  contact: contacts[index],
                  keywords: keywords,
                );
              },
              letterOf: (int index) =>
                  contacts[index].firstName ?? contacts[index].lastName ?? "",
            ),
          ),
        ],
      );
    } else {
      return Center(child: CircularProgressIndicator());
    }
  }
}
