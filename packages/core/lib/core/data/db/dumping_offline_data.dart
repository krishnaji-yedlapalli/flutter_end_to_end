import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Decodes selected JSON entries in memory, away from the UI isolate.
Future<Map<String, dynamic>> decodeArchiveJson(
  Uint8List bytes,
  Set<String> names,
) {
  return Isolate.run(() {
    final archive = ZipDecoder().decodeBytes(bytes);
    final entries = <String, dynamic>{};
    for (final name in names) {
      final file = archive.findFile(name);
      if (file == null || !file.isFile) {
        throw FormatException('Missing archive entry: $name');
      }
      entries[name] = jsonDecode(utf8.decode(file.content));
    }
    return entries;
  });
}
