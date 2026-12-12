import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/domain/repositories/contact_repository.dart';
import 'package:snail_mail_trail/domain/services/contact_manager.dart';
import 'package:watch_it/watch_it.dart';

class ContactsPage extends WatchingStatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {

  @override
  void initState() {
    super.initState();
    di.get<ContactManager>().loadContactsCommand.run();
  }

  @override
  Widget build(BuildContext context) {
    final contacts = watchValue((ContactManager m) => m.loadContactsCommand);
    final isLoading = watchValue(
      (ContactManager m) => m.loadContactsCommand.isRunning,
    );

    if (! isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: contacts.length,
        itemBuilder: (BuildContext context, int index) {
          return Card.filled(
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text(
                "${contacts[index].firstName} ${contacts[index].lastName}",
              ),
              subtitle: Text(contacts[index].dateOfBirth.toString()),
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
