import 'dart:io';

import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;

import 'utils.dart';

const URL_OLAM = "https://olam.in/open/enml/olam-enml.csv.zip";
const URL_DATUK = "https://github.com/knadh/datuk/archive/master.zip";
const URL_ALAR = "https://github.com/alar-dict/data/archive/master.zip";

void main(List<String> args) async {
  bool all = args.isEmpty;

  log("download started");

  if (all || args.contains("olam")) {
    await downloadFromZip(
      url: URL_OLAM,
      src: "olam-enml.csv",
      dst: "olam.csv",
    );
  }

  if (all || args.contains("datuk")) {
    await downloadFromZip(
      url: URL_DATUK,
      src: "datuk-master/datuk.yaml",
      dst: "datuk.yaml",
    );
  }

  if (all || args.contains("alar")) {
    await downloadFromZip(
      url: URL_ALAR,
      src: "data-master/alar.yml",
      dst: "alar.yaml",
    );
  }
}

Future<void> downloadFromZip({required String url, required String src, required String dst}) async {
  // 1. Check if the destination file already exists
  if (File(dst).existsSync()) {
    log("$dst already exists locally. Skipping download.");
    return;
  }

  // 2. Check if the zip file exists locally (cached)
  final String zipFileName = url.split('/').last;
  final File localZip = File(zipFileName);
  List<int> bytes;

  if (localZip.existsSync()) {
    log("Found local zip cached at $zipFileName, extracting...");
    bytes = localZip.readAsBytesSync();
  } else {
    log("Downloading $url");
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        bytes = response.bodyBytes;
        // Cache the zip file locally
        localZip.writeAsBytesSync(bytes);
        log("Saved zip archive locally as $zipFileName");
      } else {
        log("Error: HTTP status ${response.statusCode} when downloading $url");
        return;
      }
    } catch (e) {
      log("Network error while downloading $url: $e");
      return;
    }
  }

  // Decode the archive
  try {
    final archive = ZipDecoder().decodeBytes(bytes);
    final zippedFile = archive.findFile(src);

    if (zippedFile != null) {
      final content = zippedFile.content;
      File(dst).writeAsBytesSync(content as List<int>);
      log("Finished extracting $dst");
    } else {
      log("Error: file $src not found in zip");
    }
  } catch (e) {
    log("Error decoding zip file $zipFileName: $e");
  }
}
