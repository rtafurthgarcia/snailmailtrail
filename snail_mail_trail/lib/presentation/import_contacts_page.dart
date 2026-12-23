import 'package:material_ui/material_ui.dart';
import 'package:snail_mail_trail/data/other.dart';
import 'package:snail_mail_trail/domain/managers/import_contacts_manager.dart';
import 'package:snail_mail_trail/domain/managers/import_contacts_manager_impl.dart';
import 'package:watch_it/watch_it.dart';

class ImportContactsPage extends WatchingWidget {
  const ImportContactsPage({super.key});

  Widget buildChoiceScreen(BuildContext context, ImportChoice? choice) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        spacing: 16,
        crossAxisAlignment: .start,
        children: [
          Text(
            "1. Pick your import type.",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          RadioGroup<ImportChoice>(
            groupValue: choice,
            onChanged: (ImportChoice? value) {
              di.get<ImportContactsManager>().choice.value = value;
            },
            child: const Column(
              children: <Widget>[
                RadioListTile<ImportChoice>(
                  title: Text('Importing the local contacts'),
                  subtitle: Text(
                    "Will request the operating system to read already existing contacts.",
                  ),
                  value: ImportChoice.byLocalContactBook,
                ),
                RadioListTile<ImportChoice>(
                  title: Text('Importing a .vcf file'),
                  subtitle: Text("Will read and parse a vCard."),
                  value: ImportChoice.byVCF,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLoadScreen(BuildContext context, ImportChoice? choice) {
    return Center(child: Column(children: [Text('Loading...')]));
  }

  @override
  Widget build(BuildContext context) {
    callOnce((_) {
      // creates a scope when the widget mounts and automatically cleans it up on dispose:
      pushScope(
        init: (getIt) {
          getIt.registerSingleton<ImportContactsManager>(
            ImportContactsManagerImpl(),
          );
        },
      );
    });

    final step = watchValue((ImportContactsManager m) => m.step);
    final choice = watchValue((ImportContactsManager m) => m.choice);

    Widget screen;

    switch (step) {
      case ImportStep.choice:
        screen = buildChoiceScreen(context, choice);
        break;
      case ImportStep.loading:
        screen = buildLoadScreen(context, choice);
        break;
      case ImportStep.done:
        throw UnimplementedError();
      case _:
        throw UnimplementedError();
    }

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          actions: [
            TextButton.icon(
              icon: Icon(Icons.cancel_sharp),
              onPressed: () {
                Navigator.of(context).pop();
              },
              label: const Text('Cancel'),
            ),
            TextButton.icon(
              icon: Icon(Icons.skip_next_sharp),
              onPressed: choice != null
                  ? () {
                      di<ImportContactsManager>().step.value =
                          ImportStep.values[step.index + 1];
                    }
                  : null,
              label: const Text('Next'),
            ),
          ],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: "Back",
            onPressed: () async {
              if (di<ImportContactsManager>().step.value.index > 1) {
                await showAdaptiveDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog.adaptive(
                      title: const Text('Abort import?'),
                      content: const Text("No contact will be imported."),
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
        ),
        body: screen,
      ),
    );
  }
}
