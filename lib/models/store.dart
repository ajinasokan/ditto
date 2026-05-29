import 'package:store_keeper/store_keeper.dart' show Store;
import 'dart:convert';
import 'entry.dart';
import 'word.dart';

@pragma("model", "patchWith")
class OlamStore extends Store {
  bool storeLoaded;

  String query;
  List<Word> searchResults;

  @pragma('json:recent')
  List<Entry> recent;

  @pragma('json:bookmarks')
  List<Entry> bookmarks;

  @pragma('json:night_mode')
  bool nightMode;

  @pragma('json:easy_paste')
  bool easyPaste;

  @pragma('json:clipped_string')
  String clippedString;

  List<String> words;
  List<String> hashes;
  List<Word> parsedWords;

  Entry selectedEntry;

  @pragma('json:selected_tts')
  String selectedTTSLanguage;

  @pragma('json:tts_langs')
  Map<String, dynamic> ttsLanguages;

  OlamStore({
    this.storeLoaded = false,
    this.query = "",
    List<Word>? searchResults,
    List<Entry>? recent,
    List<Entry>? bookmarks,
    this.nightMode = false,
    this.easyPaste = false,
    this.clippedString = "",
    List<String>? words,
    List<String>? hashes,
    List<Word>? parsedWords,
    Entry? selectedEntry,
    this.selectedTTSLanguage = "Default",
    Map<String, dynamic>? ttsLanguages,
  })  : searchResults = searchResults ?? [],
        recent = recent ?? [],
        bookmarks = bookmarks ?? [],
        words = words ?? [],
        hashes = hashes ?? [],
        parsedWords = parsedWords ?? [],
        selectedEntry = selectedEntry ?? Entry(),
        ttsLanguages = ttsLanguages ?? {"Default": "default"};

  void patch(Map data) {
    recent = (data['recent'] ?? [])
        .map((i) => Entry.fromMap(i as Map))
        .toList()
        .cast<Entry>();
    bookmarks = (data['bookmarks'] ?? [])
        .map((i) => Entry.fromMap(i as Map))
        .toList()
        .cast<Entry>();
    nightMode = (data['night_mode'] ?? false) as bool;
    easyPaste = (data['easy_paste'] ?? false) as bool;
    clippedString = (data['clipped_string'] ?? "") as String;
    selectedTTSLanguage = (data['selected_tts'] ?? "Default") as String;
    ttsLanguages = (data['tts_langs'] ?? {"Default": "default"}) as Map<String, dynamic>;
  }

  factory OlamStore.fromMap(Map data) {
    return OlamStore()..patch(data);
  }

  Map<String, dynamic> toMap() => {
        'recent': recent.map((i) => i.toMap()).toList(),
        'bookmarks': bookmarks.map((i) => i.toMap()).toList(),
        'night_mode': nightMode,
        'easy_paste': easyPaste,
        'clipped_string': clippedString,
        'selected_tts': selectedTTSLanguage,
        'tts_langs': ttsLanguages,
      };
  String toJson() => json.encode(toMap());
  Map<String, dynamic> serialize() => {
        'storeLoaded': storeLoaded,
        'query': query,
        'searchResults': searchResults.map((i) => i.serialize()).toList(),
        'recent': recent.map((i) => i.serialize()).toList(),
        'bookmarks': bookmarks.map((i) => i.serialize()).toList(),
        'nightMode': nightMode,
        'easyPaste': easyPaste,
        'clippedString': clippedString,
        'words': words,
        'selectedEntry': selectedEntry.serialize(),
        'selectedTTSLanguage': selectedTTSLanguage,
        'ttsLanguages': ttsLanguages,
      };

  void patchWith(OlamStore clone) {
    storeLoaded = clone.storeLoaded;
    query = clone.query;
    searchResults = clone.searchResults;
    recent = clone.recent;
    bookmarks = clone.bookmarks;
    nightMode = clone.nightMode;
    easyPaste = clone.easyPaste;
    clippedString = clone.clippedString;
    words = clone.words;
    hashes = clone.hashes;
    parsedWords = clone.parsedWords;
    selectedEntry = clone.selectedEntry;
    selectedTTSLanguage = clone.selectedTTSLanguage;
    ttsLanguages = clone.ttsLanguages;
  }

  factory OlamStore.clone(OlamStore from) => OlamStore(
        storeLoaded: from.storeLoaded,
        query: from.query,
        searchResults: from.searchResults,
        recent: from.recent,
        bookmarks: from.bookmarks,
        nightMode: from.nightMode,
        easyPaste: from.easyPaste,
        clippedString: from.clippedString,
        words: from.words,
        hashes: from.hashes,
        parsedWords: from.parsedWords,
        selectedEntry: from.selectedEntry,
        selectedTTSLanguage: from.selectedTTSLanguage,
        ttsLanguages: from.ttsLanguages,
      );

  factory OlamStore.fromJson(String data) =>
      OlamStore.fromMap(json.decode(data) as Map);
}
