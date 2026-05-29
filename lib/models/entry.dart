import 'dart:convert';
import 'definition.dart';

@pragma("model")
class Entry {
  @pragma('json:database_id')
  int? databaseId;

  @pragma('json:word')
  String word;

  @pragma('json:info')
  String info;

  @pragma('json:definitions')
  List<Definition> definitions;

  Entry({
    this.databaseId,
    this.word = "",
    this.info = "",
    List<Definition>? definitions,
  }) : definitions = definitions ?? [];

  void patch(Map data) {
    databaseId = data['database_id'] as int?;
    word = (data['word'] ?? "") as String;
    info = (data['info'] ?? "") as String;
    definitions = (data['definitions'] ?? [])
        .map((i) => Definition.fromMap(i as Map))
        .toList()
        .cast<Definition>();
  }

  factory Entry.fromMap(Map data) {
    return Entry()..patch(data);
  }

  Map<String, dynamic> toMap() => {
        'database_id': databaseId,
        'word': word,
        'info': info,
        'definitions': definitions.map((i) => i.toMap()).toList(),
      };
  String toJson() => json.encode(toMap());
  Map<String, dynamic> serialize() => {
        'databaseId': databaseId,
        'word': word,
        'info': info,
        'definitions': definitions.map((i) => i.serialize()).toList(),
      };

  factory Entry.clone(Entry from) => Entry(
        databaseId: from.databaseId,
        word: from.word,
        info: from.info,
        definitions: from.definitions,
      );

  factory Entry.fromJson(String data) => Entry.fromMap(json.decode(data) as Map);
}
