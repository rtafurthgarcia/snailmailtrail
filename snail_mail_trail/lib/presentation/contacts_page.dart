import 'package:material_ui/material_ui.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: 16,
      itemBuilder: (BuildContext context, int index) {
        return Container(
          child: Card.filled(
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text("Full name"),
              subtitle: Text("Country"),
            )
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return index % 5 == 0 ? const SizedBox(
          height: 1.0,
          width: double.infinity,
          child: ColoredBox(color: Color(0xFF000000)),
        ): const SizedBox(
          height: 0.0,
          width: double.infinity,
          child: ColoredBox(color: Color(0xFF000000)),
        ); 
      },
    );
  }
}
