import 'dart:io';
import 'models.dart';
import 'parsers.dart';
import 'serializer.dart';
import 'utils.dart';

List<Entry> olam = [];
List<Entry> alar = [];

String findAssetPath(String filename) {
  if (Directory("assets").existsSync()) return "assets/$filename";
  if (Directory("../assets").existsSync()) return "../assets/$filename";
  try {
    final scriptUri = Platform.script;
    if (scriptUri.isScheme("file")) {
      final scriptDir = File(scriptUri.toFilePath()).parent.path;
      final localDir = Directory("$scriptDir/../assets");
      if (localDir.existsSync()) return "$scriptDir/../assets/$filename";
    }
  } catch (_) {}
  return "../assets/$filename";
}

void main(List<String> args) {
  if (args.contains("olam")) {
    olam = parseOlam();
    olam.addAll(parseDatuk());
    log("olam", "sorting");
    olam.sort((a, b) => a.word.compareTo(b.word));
    serialize(olam, findAssetPath("defs.bin"), findAssetPath("words.bin"));
    olam.sort((a, b) => a.hash.compareTo(b.hash));
    serializeHashes(olam, findAssetPath("hashes.bin"));
  }

  if (args.contains("alar")) {
    alar = parseAlar();
    log("alar", "sorting");
    alar.sort((a, b) => a.word.compareTo(b.word));
    alar = alar.where((element) {
      if (element.word.codeUnitAt(0) >= 3200 &&
          element.word.codeUnitAt(0) <= 3327) {
        return true;
      }
      print("removing ${element.word}");
      return false;
    }).toList();
    serialize(alar, findAssetPath("defs.bin"), findAssetPath("words.bin"));
    alar.sort((a, b) {
      if (a.hash != b.hash) {
        return a.hash.compareTo(b.hash);
      } else {
        return a.index.compareTo(b.index);
      }
    });
    serializeHashes(alar, findAssetPath("hashes.bin"));
  }

  if (args.contains("sample")) {
    List<Entry> sample = parseSample();
    log("sample", "sorting");
    sample.sort((a, b) => a.word.compareTo(b.word));
    serialize(sample, findAssetPath("defs.bin"), findAssetPath("words.bin"));
    sample.sort((a, b) {
      if (a.hash != b.hash) {
        return a.hash.compareTo(b.hash);
      } else {
        return a.index.compareTo(b.index);
      }
    });
    serializeHashes(sample, findAssetPath("hashes.bin"));
  }
}
