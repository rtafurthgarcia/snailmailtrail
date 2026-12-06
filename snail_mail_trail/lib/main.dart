import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Snail mail overview"),
          actions: [
            IconButton(
              onPressed: () => {},
              tooltip: "Register mail from a photo", 
              icon: Icon(Icons.add_a_photo)), 
            IconButton(
              tooltip: "Register mail manually",
              onPressed: () => {}, 
              icon: Icon(Icons.library_add)),
            IconButton(
              onPressed: () => {}, 
              tooltip: "Plan next mail",
              icon: Icon(Icons.more_time))
          ], 
        ),
        body: Center(child: Text('Hello World!')),
        bottomNavigationBar: NavigationBar(
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.mail_sharp),
              label: 'Mails',
            ),
            NavigationDestination(
              icon: Icon(Icons.contact_mail_sharp),
              label: 'Contacts',
            ),
          ],
        ),
      ),
    );
  }
}
