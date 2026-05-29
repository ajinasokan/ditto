import 'dart:io';
import 'package:dart_phonetics/dart_phonetics.dart';
import 'package:ditto/word_hashing.dart';

import 'models.dart';
import 'utils.dart';
import 'package:csv/csv.dart';
import 'package:yaml/yaml.dart';

File findFile(String filename) {
  if (File(filename).existsSync()) return File(filename);
  if (File("scripts/$filename").existsSync()) return File("scripts/$filename");
  if (File("../$filename").existsSync()) return File("../$filename");
  try {
    final scriptUri = Platform.script;
    if (scriptUri.isScheme("file")) {
      final scriptDir = File(scriptUri.toFilePath()).parent.path;
      final localFile = File("$scriptDir/$filename");
      if (localFile.existsSync()) return localFile;
      final parentLocalFile = File("$scriptDir/../$filename");
      if (parentLocalFile.existsSync()) return parentLocalFile;
    }
  } catch (_) {}
  return File(filename);
}

List<Entry> parseAlar() {
  log("alar", "loading");
  var corpus = findFile("alar.yaml").readAsStringSync();
  log("alar", "parsing");

  YamlList entries = loadYaml(corpus) as YamlList;

  Map<String, Entry> entryMap = {};
  List<Entry> words = [];
  for (var entry in entries) {
    if (entry is! Map) continue;
    final entryKey = entry["entry"] as String?;
    if (entryKey == null) continue;
    
    Entry alarEntry;
    if (entryMap.containsKey(entryKey)) {
      alarEntry = entryMap[entryKey]!;
    } else {
      alarEntry = Entry();
      words.add(alarEntry);
      entryMap[entryKey] = alarEntry;
    }

    alarEntry.word = entryKey;
    alarEntry.info = (entry["info"] ?? "") as String;
    alarEntry.phone = (entry["phone"] ?? "") as String;
    alarEntry.hash = KNPhone.instance.encode(alarEntry.word);
    alarEntry.definitions = [];
    final defs = entry["defs"] as List?;
    if (defs != null) {
      for (int i = 0; i < defs.length; i++) {
        var def = Definition();
        def.partOfSpeech = (defs[i]["type"] ?? "") as String;
        def.definition = (defs[i]["entry"] ?? "") as String;
        alarEntry.definitions.add(def);
      }
    }
  }
  log("alar count", words.length);
  return words;
}

List<Entry> parseDatuk() {
  log("datuk", "loading");
  var corpus = findFile("datuk.yaml").readAsStringSync();
  log("datuk", "parsing");

  YamlList entries = loadYaml(corpus) as YamlList;

  List<Entry> words = [];
  for (var entry in entries) {
    if (entry is! Map) continue;
    var datukEntry = Entry();
    datukEntry.word = (entry["entry"] ?? "") as String;
    datukEntry.hash = MLPhone.instance.encode(datukEntry.word);
    datukEntry.info = (entry["info"] ?? "") as String;
    datukEntry.definitions = [];
    final defs = entry["defs"] as List?;
    if (defs != null) {
      for (int i = 0; i < defs.length; i++) {
        var def = Definition();
        def.partOfSpeech = (defs[i]["type"] ?? "") as String;
        def.definition = (defs[i]["entry"] ?? "") as String;
        datukEntry.definitions.add(def);
      }
    }
    words.add(datukEntry);
  }
  log("datuk count", words.length);
  return words;
}

List<Entry> parseOlam() {
  log("csv", "loading");
  String csv = findFile("olam.csv").readAsStringSync();
  log("csv", "parsing");
  List<List<dynamic>> items = Csv(fieldDelimiter: "\t").decode(csv);
  log("count", items.length);

  log("dict", "building structures");
  Map<String, Entry> map = {};
  List<Entry> words = [];

  final metaPhone = DoubleMetaphone.withMaxLength(12);

  for (int i = 1; i < items.length; i++) {
    String itemWord = items[i][1].toString();
    String itemPOS = items[i][2].toString();
    String itemDef = items[i][3].toString();

    Entry word;
    if (map.containsKey(itemWord)) {
      word = map[itemWord]!;
    } else {
      word = Entry();
      word.definitions = [];
      word.info = "";
      words.add(word);
      map[itemWord] = word;
    }

    word.word = itemWord;
    word.hash = metaPhone.encode(itemWord)?.primary ?? "";
    var def = Definition();
    def.partOfSpeech = itemPOS;
    def.definition = itemDef;
    word.definitions.add(def);
  }
  log("olam count", words.length);
  return words;
}

List<Entry> parseSample() {
  log("sample", "loading");
  var corpus = findFile("sample_data/sample.yaml").readAsStringSync();
  log("sample", "parsing");

  YamlList entries = loadYaml(corpus) as YamlList;

  Map<String, Entry> entryMap = {};
  List<Entry> words = [];
  final metaPhone = DoubleMetaphone.withMaxLength(12);

  for (var entry in entries) {
    if (entry is! Map) continue;
    final entryKey = entry["entry"] as String?;
    if (entryKey == null) continue;
    
    Entry sampleEntry;
    if (entryMap.containsKey(entryKey)) {
      sampleEntry = entryMap[entryKey]!;
    } else {
      sampleEntry = Entry();
      words.add(sampleEntry);
      entryMap[entryKey] = sampleEntry;
    }

    sampleEntry.word = entryKey;
    sampleEntry.info = (entry["info"] ?? "") as String;
    sampleEntry.phone = (entry["phone"] ?? "") as String;
    sampleEntry.hash = metaPhone.encode(sampleEntry.word)?.primary ?? "";
    sampleEntry.definitions = [];
    final defs = entry["defs"] as List?;
    if (defs != null) {
      for (int i = 0; i < defs.length; i++) {
        var def = Definition();
        def.partOfSpeech = (defs[i]["type"] ?? "") as String;
        def.definition = (defs[i]["entry"] ?? "") as String;
        sampleEntry.definitions.add(def);
      }
    }
  }
  log("sample count", words.length);
  return words;
}
