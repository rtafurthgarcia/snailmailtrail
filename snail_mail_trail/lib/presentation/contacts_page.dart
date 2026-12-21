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
  void didPopNext() {
    di<ContactsPageManager>().loadContactsCommand.run();
  }

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      di<ContactsPageManager>().loadContactsCommand.run();
    });
    
    // Use registerHandler to handle command errors
    // Shows error dialog or snackbar when command fails
    registerHandler(
      select: (ContactsPageManager m) => m.loadContactsCommand.errors,
      handler: (context, error, _) {
        // Show error dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(error.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      },
    );

    final contacts = watchValue((ContactsPageManager m) => m.loadContactsCommand);
    final isLoading = watchValue((ContactsPageManager m) => m.loadContactsCommand.isRunning);

    if (! isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: contacts.length,
        itemBuilder: (BuildContext context, int index) {
          return ContactCard(contact: contacts[index]);
        },
        separatorBuilder: (BuildContext context, int index) {
          return index % 5 == 0
              ? const SizedBox(
                  height: 1.0,
                  width: double.infinity,
                  child: ColoredBox(color: Color(0xFF000000)),
                )
              : const SizedBox(
                  height: 0.0,
                  width: double.infinity,
                  child: ColoredBox(color: Color(0xFF000000)),
                );
        },
      );
    } else {
      return Center(child: CircularProgressIndicator());
    }
  }
}