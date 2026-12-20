import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/domain/managers/contacts_manager.dart';
import 'package:watch_it/watch_it.dart';

class ContactsPage extends WatchingWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      di<ContactsManager>().loadContactsCommand.run();
    });

    
    // Use registerHandler to handle command errors
    // Shows error dialog or snackbar when command fails
    registerHandler(
      select: (ContactsManager m) => m.loadContactsCommand.errors,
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
                  di<ContactsManager>().loadContactsCommand.run();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      },
    );

    final contacts = watchValue((ContactsManager m) => m.loadContactsCommand);
    final isLoading = watchValue((ContactsManager m) => m.loadContactsCommand.isRunning);

    if (! isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: contacts.length,
        itemBuilder: (BuildContext context, int index) {
          return Card.filled(
            key: Key("c${contacts[index].id}"),
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text(
                "${contacts[index].firstName} ${contacts[index].lastName}",
              ),
              subtitle: Text(contacts[index].dateOfBirth?.toString() ?? "",),
            ),
          );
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
      return CircularProgressIndicator();
    }
  }
}
