import 'package:flutter/services.dart';

class FlutterRawAssets {
  static final Map<String, ByteData> _cache = {};

  static Future<Uint8List> getBytes(String path, int offset, int length) async {
    if (!_cache.containsKey(path)) {
      _cache[path] = await rootBundle.load(path);
    }
    final byteData = _cache[path]!;
    return byteData.buffer.asUint8List(byteData.offsetInBytes + offset, length);
  }
}
