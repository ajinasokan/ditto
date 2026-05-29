import 'dart:convert';

@pragma('model')
class Word {
  String word;
  int offset;
  int definitionCount;

  Word({
    this.word = "",
    this.offset = 0,
    this.definitionCount = 0,
  });

  void patch(Map data) {
    word = (data['word'] ?? "") as String;
    offset = (data['offset'] ?? 0) as int;
    definitionCount = (data['definitionCount'] ?? 0) as int;
  }

  factory Word.fromMap(Map data) {
    return Word()..patch(data);
  }

  Map<String, dynamic> toMap() => {
        'word': word,
        'offset': offset,
        'definitionCount': definitionCount,
      };
  String toJson() => json.encode(toMap());
  Map<String, dynamic> serialize() => {
        'word': word,
        'offset': offset,
        'definitionCount': definitionCount,
      };

  factory Word.clone(Word from) => Word(
        word: from.word,
        offset: from.offset,
        definitionCount: from.definitionCount,
      );

  factory Word.fromJson(String data) => Word.fromMap(json.decode(data) as Map);
}
