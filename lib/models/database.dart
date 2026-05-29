import 'dart:convert';
import 'entry.dart';

@pragma("model")
class Database {
  @pragma('json:entries')
  List<Entry> entries;

  Database({
    List<Entry>? entries,
  }) : entries = entries ?? [];

  void patch(Map data) {
    entries = (data['entries'] ?? [])
        .map((i) => Entry.fromMap(i as Map))
        .toList()
        .cast<Entry>();
  }

  factory Database.fromMap(Map data) {
    return Database()..patch(data);
  }

  Map<String, dynamic> toMap() => {
        'entries': entries.map((i) => i.toMap()).toList(),
      };
  String toJson() => json.encode(toMap());
  Map<String, dynamic> serialize() => {
        'entries': entries.map((i) => i.serialize()).toList(),
      };

  factory Database.clone(Database from) => Database(
        entries: from.entries,
      );

  factory Database.fromJson(String data) => Database.fromMap(json.decode(data) as Map);
}
