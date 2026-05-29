// ignore_for_file: use_build_context_synchronously
import 'dart:typed_data';

import 'package:ditto/app.dart';
import 'package:dart_phonetics/dart_phonetics.dart';

class LoadWords extends Mutation<OlamStore> {
  final BuildContext context;

  LoadWords(this.context);

  @override
  exec() async {
    var data =
        await DefaultAssetBundle.of(context).loadString("assets/words.bin");
    store.words.clear();
    store.words.addAll(data.split("\n"));

    // Pre-parse words into List<Word> for fast scrolling and O(1) lookups
    store.parsedWords.clear();
    for (int i = 0; i < store.words.length; i++) {
      final line = store.words[i].trim();
      if (line.isEmpty) continue;
      final parts = line.split("\t");
      if (parts.length >= 3) {
        store.parsedWords.add(Word(
          word: parts[1],
          offset: int.parse(parts[0]),
          definitionCount: int.parse(parts[2]),
        ));
      }
    }

    data = await DefaultAssetBundle.of(context).loadString("assets/hashes.bin");
    store.hashes.clear();
    store.hashes.addAll(data.split("\n"));
  }
}

class FetchMeaning extends Mutation<OlamStore> {
  final Word selectedWord;

  FetchMeaning(this.selectedWord);

  @override
  void exec() async {
    // find length of the block
    final packLenBytes = await FlutterRawAssets.getBytes(
        "assets/defs.bin", selectedWord.offset, 4);

    int packLen = ByteData.sublistView(packLenBytes).getInt32(0);

    // read the whole block
    final bytes = await FlutterRawAssets.getBytes(
        "assets/defs.bin", selectedWord.offset + 4, packLen);

    final byteData = ByteData.sublistView(bytes);
    int offset = 0;
    var wordLen = byteData.getInt32(offset);
    offset += 4;
    var word = utf8.decode(bytes.sublist(offset, offset + wordLen));
    offset += wordLen;
    var infoLen = byteData.getInt32(offset);
    offset += 4;
    var info = utf8.decode(bytes.sublist(offset, offset + infoLen));
    offset += infoLen;

    List<Definition> definitions = [];
    var defCount = byteData.getInt32(offset);
    offset += 4;
    for (int i = 0; i < defCount; i++) {
      var defLen = byteData.getInt32(offset);
      offset += 4;
      var definition = utf8.decode(bytes.sublist(offset, offset + defLen));
      offset += defLen;
      var posLen = byteData.getInt32(offset);
      offset += 4;
      var partOfSpeech = utf8.decode(bytes.sublist(offset, offset + posLen));
      offset += posLen;

      definitions.add(Definition(
        definition: definition,
        partOfSpeech: partOfSpeech,
      ));
    }

    var entry = Entry(
      word: word,
      info: info,
      definitions: definitions,
    );

    later(() => SetMeaning(entry));
    later(() => AddToRecent(entry));
  }
}

class SearchWord extends Mutation<OlamStore> {
  String query;

  SearchWord(this.query);

  static Word getWordAt(int index, OlamStore store) {
    if (index >= 0 && index < store.parsedWords.length) {
      return store.parsedWords[index];
    }
    var entry = store.words[index].split("\t");
    return Word(
      word: entry[1],
      offset: int.parse(entry[0]),
      definitionCount: int.parse(entry[2]),
    );
  }

  int get totalLength => store.parsedWords.length;

  static int binarySearch(
      String Function(int) itemGetter, int count, String value) {
    var min = 0;
    var max = count;
    while (min < max) {
      var mid = min + ((max - min) >> 1);
      var element = itemGetter(mid);
      var comp = element.compareTo(value);
      if (comp == 0) return mid;
      if (comp < 0) {
        min = mid + 1;
      } else {
        max = mid;
      }
    }
    return -1;
  }

  static int approxBinarySearch(
      String Function(int) itemGetter, int count, String item) {
    int min = 0;
    int max = count;
    int mid = 0;
    while (min < max) {
      mid = min + ((max - min) >> 1);
      int comp = itemGetter(mid).compareTo(item);
      if (comp == 0) break;
      if (comp < 0) {
        min = mid + 1;
      } else {
        max = mid;
      }
    }

    // backtrack to the first occurance of the item
    while (mid - 1 >= 0 && itemGetter(mid - 1).startsWith(item)) {
      mid = mid - 1;
    }

    return mid;
  }

  @override
  void exec() {
    store.query = query;
    store.searchResults.clear();

    // 0. lower case query
    // 1. search for exact match with binarySearch.
    //    if match found then add that and next 10 items to search results.
    // 2. else build hash of query
    //   2.1 if query is in english do DoubleMetaphone
    //       if in malayalam do mlphone
    //       if in kannada do knphone
    //   2.2 do approxBinarySearch on hashes.
    //       check index of the result in the word list.
    //       add word and next 10 items to results.

    // NOOP if query is blank
    if (query.trim() == "") return;

    query = query.toLowerCase();

    // exact match search
    int mid = binarySearch(
      (i) => store.parsedWords[i].word.toLowerCase(),
      store.parsedWords.length,
      query,
    );
    if (mid != -1) {
      var endIndex = mid + 30 < totalLength ? mid + 30 : totalLength;
      for (int i = mid; i < endIndex; i++) {
        var word = getWordAt(i, store);
        store.searchResults.add(word);
      }
      return;
    }

    bool isKannada(String input) =>
        input.codeUnitAt(0) >= 3200 && input.codeUnitAt(0) <= 3327;
    bool isMalayalam(String input) =>
        input.codeUnitAt(0) >= 3328 && input.codeUnitAt(0) <= 3455;

    if (isKannada(query)) {
      query = KNPhone.instance.encode(query);
    } else if (isMalayalam(query)) {
      query = MLPhone.instance.encode(query);
    } else {
      query = DoubleMetaphone.withMaxLength(12).encode(query)?.primary ?? "";
    }

    // problem is multiple words result in same hash
    // when binary searched hash might be found at end of the list
    // of similar hashes
    mid = approxBinarySearch(
      (i) => store.hashes[i].split("\t")[0],
      store.hashes.length,
      query,
    );

    var endIndex = mid + 30 < totalLength ? mid + 30 : totalLength;
    for (int i = mid; i < endIndex; i++) {
      // print(store.hashes[i].split("\t")[0]);
      // print(int.parse(store.hashes[i].split("\t")[1]));
      var word = getWordAt(int.parse(store.hashes[i].split("\t")[1]), store);
      store.searchResults.add(word);
    }
  }
}

class SetMeaning extends Mutation<OlamStore> {
  final Entry entry;

  SetMeaning(this.entry);

  @override
  void exec() {
    store.selectedEntry = entry;
  }
}
