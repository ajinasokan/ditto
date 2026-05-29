import 'package:ditto/app.dart';

FlutterTts flutterTts = FlutterTts();

class InitTTS extends Mutation<OlamStore> {
  @override
  exec() async {
    try {
      final langs = await flutterTts.getLanguages;

      if (langs != null) {
        store.ttsLanguages.clear();
        store.ttsLanguages = {"Default": "default"};
        langs.forEach((lang) {
          final langStr = lang.toString();
          final langLower = langStr.toLowerCase();
          
          if (langLower.startsWith("en") || langLower.startsWith("ml") || langLower.startsWith("kn")) {
            String name = langStr;
            if (langLower.startsWith("en")) {
              if (langStr.contains("US") || langStr.contains("us")) {
                name = "English (United States)";
              } else if (langStr.contains("GB") || langStr.contains("gb")) {
                name = "English (United Kingdom)";
              } else if (langStr.contains("AU") || langStr.contains("au")) {
                name = "English (Australia)";
              } else if (langStr.contains("IN") || langStr.contains("in")) {
                name = "English (India)";
              } else if (langStr.contains("IE") || langStr.contains("ie")) {
                name = "English (Ireland)";
              } else if (langStr.contains("ZA") || langStr.contains("za")) {
                name = "English (South Africa)";
              } else {
                name = "English ($langStr)";
              }
            } else if (langLower.startsWith("ml")) {
              name = "Malayalam ($langStr)";
            } else if (langLower.startsWith("kn")) {
              name = "Kannada ($langStr)";
            }
            store.ttsLanguages[name] = langStr;
          }
        });
      }
    } catch (e) {
      debugPrint("TTS init failed: $e");
    }
  }
}

class Speak extends Mutation<OlamStore> {
  @override
  exec() async {
    try {
      if (store.selectedTTSLanguage != "Default") {
        final langCode = store.ttsLanguages[store.selectedTTSLanguage];
        if (langCode != null) {
          await flutterTts.setLanguage(langCode);
        }
      }
      await flutterTts.speak(store.selectedEntry.word);
    } catch (e) {
      debugPrint("TTS speak failed: $e");
    }
  }
}

class SetTTSLanguage extends Mutation<OlamStore> {
  String lang;

  SetTTSLanguage(this.lang);

  @override
  void exec() async {
    store.selectedTTSLanguage = lang;
    later(() => SaveStore());
  }
}
