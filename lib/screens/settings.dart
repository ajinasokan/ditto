// ignore_for_file: avoid_unnecessary_containers, use_build_context_synchronously
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../app.dart';

class Settings extends StatelessWidget {
  const Settings({Key? key}) : super(key: key);

  Widget header(BuildContext context, String title) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16.0, left: 16.0),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.withAlpha(50))),
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    StoreKeeper.listen(context, to: [
      LoadStore,
      ToggleNightMode,
      ToggleEasyPaste,
      SetTTSLanguage,
      InitTTS,
    ]);
    var store = (StoreKeeper.store as OlamStore);
    return Container(
      child: ListView(
        children: <Widget>[
          header(context, "Addons"),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text("Night mode"),
            subtitle: const Text("Switches to darker colors"),
            trailing: CupertinoSwitch(
              activeTrackColor: Theme.of(context).colorScheme.secondary,
              value: store.nightMode,
              onChanged: (newVal) {
                ToggleNightMode(newVal);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.content_paste),
            title: const Text("Easy paste"),
            subtitle: const Text("Search with copied text"),
            trailing: CupertinoSwitch(
              activeTrackColor: Theme.of(context).colorScheme.secondary,
              value: store.easyPaste,
              onChanged: (newVal) {
                ToggleEasyPaste(newVal);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.radio_button_checked),
            title: const Text("Text to speech"),
            subtitle: Text("Locale: ${store.selectedTTSLanguage}"),
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text(
                      'Available locales in device',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                    ),
                    titlePadding: const EdgeInsets.only(
                      top: 32,
                      left: 32,
                      right: 32,
                      bottom: 16,
                    ),
                    contentPadding: const EdgeInsets.only(bottom: 16),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: store.ttsLanguages.keys.map((lang) {
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 32,
                          ),
                          title: Text(lang),
                          onTap: () {
                            SetTTSLanguage(lang);
                            Navigator.pop(context);
                          },
                        );
                      }).toList(),
                    ),
                  );
                },
              );
            },
          ),
          Container(height: 16),
          header(context, "Privacy"),
          ListTile(
            title: const Text("Clear recent searches"),
            onTap: () async {
              showDialog<void>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    content: const Text('Do you want to clear recent searches?'),
                    actions: <Widget>[
                      TextButton(
                        child: const Text('Cancel'),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                      TextButton(
                        child: const Text('Clear'),
                        onPressed: () {
                          ClearRecent();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
          ListTile(
            title: const Text("Clear bookmarks"),
            onTap: () async {
              showDialog<void>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    content: const Text('Do you want to clear recent bookmarks?'),
                    actions: <Widget>[
                      TextButton(
                        child: const Text('Cancel'),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                      TextButton(
                        child: const Text('Clear'),
                        onPressed: () {
                          ClearBookmarks();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
          ListTile(
            title: const Text("Export data"),
            onTap: () async {
              if (kIsWeb) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Export is not supported in the Web preview."),
                ));
                return;
              }
              try {
                final dir = await getApplicationDocumentsDirectory();
                final path = p.join(dir.path, "${flavour.name}_export.json");
                await File(path).writeAsString(store.toJson());

                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text("Saved to $path"),
                ));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text("Export failed: $e"),
                  backgroundColor: Colors.red,
                ));
              }
            },
          ),
          ListTile(
            title: const Text("Import data"),
            onTap: () async {
              if (kIsWeb) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text("Import is not supported in the Web preview."),
                ));
                return;
              }
              try {
                FilePickerResult? result = await FilePicker.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['json'],
                );
                if (result != null) {
                  final file = result.files.single;
                  String? json;
                  if (file.path != null) {
                    json = await File(file.path!).readAsString();
                  } else if (file.bytes != null) {
                    json = utf8.decode(file.bytes!);
                  }

                  if (json != null) {
                    store.patchWith(OlamStore.fromJson(json));
                    SaveStore();
                    await Future.delayed(const Duration(milliseconds: 500));
                    LoadStore();
                    await Future.delayed(const Duration(milliseconds: 100));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("Import successful"),
                    ));
                  }
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text("Import failed: $e"),
                  backgroundColor: Colors.red,
                ));
              }
            },
          ),
          Container(height: 16),
          header(context, "About"),
          Container(
            padding: const EdgeInsets.all(16),
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium,
                children: md2map(flavour.about).map((map) {
                  if (map["type"] == "link") {
                    return TextSpan(
                      recognizer: TapGestureRecognizer()
                        ..onTap = () async {
                          final link = map["link"];
                          if (link != null) {
                            final uri = Uri.tryParse(link);
                            if (uri != null) {
                              await launchUrl(uri);
                            }
                          }
                        },
                      text: map["value"],
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.blue),
                    );
                  } else {
                    return TextSpan(
                      text: map["value"],
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  }
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
