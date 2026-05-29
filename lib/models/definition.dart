import 'dart:convert';

@pragma("model")
class Definition {
  @pragma('json:definition')
  String definition;

  @pragma('json:part_of_speech')
  String partOfSpeech;

  Definition({
    this.definition = "",
    this.partOfSpeech = "",
  });

  void patch(Map data) {
    definition = data['definition'] ?? "";
    partOfSpeech = data['part_of_speech'] ?? "";
  }

  factory Definition.fromMap(Map data) {
    return Definition()..patch(data);
  }

  Map<String, dynamic> toMap() => {
        'definition': definition,
        'part_of_speech': partOfSpeech,
      };
  String toJson() => json.encode(toMap());
  Map<String, dynamic> serialize() => {
        'definition': definition,
        'partOfSpeech': partOfSpeech,
      };

  factory Definition.clone(Definition from) => Definition(
        definition: from.definition,
        partOfSpeech: from.partOfSpeech,
      );

  factory Definition.fromJson(String data) =>
      Definition.fromMap(json.decode(data) as Map);
}
