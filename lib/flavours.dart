import 'package:ditto/word_hashing.dart';
import 'package:dart_phonetics/dart_phonetics.dart';
import 'config.dart' as config;

abstract class Flavour {
  String get name;
  String get title;
  String get searchHint;
  String get searchTab;
  String get bookmarkTab;
  String get wordIndexTab;
  String get settingsTab;
  String get about;
  String hashWord(String input);
}

class CustomFlavour extends Flavour {
  @override
  String get name => config.appName;

  @override
  String get title => config.appTitle;

  @override
  String get searchHint => config.searchHint;

  @override
  String get searchTab => config.searchTab;

  @override
  String get bookmarkTab => config.bookmarkTab;

  @override
  String get wordIndexTab => config.wordIndexTab;

  @override
  String get settingsTab => config.settingsTab;

  @override
  String get about => config.aboutText;

  @override
  String hashWord(String input) {
    if (config.phoneticLanguage == "kannada") {
      return hashKannada(input);
    } else if (config.phoneticLanguage == "malayalam") {
      return hashMalayalam(input);
    } else {
      return DoubleMetaphone.withMaxLength(12).encode(input)?.primary ?? "";
    }
  }
}

