import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<File> _file(String key) async {
  final dir = await getApplicationDocumentsDirectory();
  return File('${dir.path}/$key');
}

// Avoid concurrent autosaves renaming the same temporary file.
Future<void> _pending = Future.value();
Future<void> _enqueue(Future<void> Function() operation) {
  final result = _pending.then((_) => operation());
  _pending = result.catchError((Object _) {});
  return result;
}

Future<String?> readSave(String key) async {
  await _pending;
  final file = await _file(key);
  return await file.exists() ? file.readAsString() : null;
}

Future<void> writeSave(String key, String content) => _enqueue(() async {
  final file = await _file(key);
  final tmp = File('${file.path}.tmp');
  await tmp.writeAsString(content, flush: true);
  await tmp.rename(file.path);
});
Future<void> clearSaveFile(String key) => _enqueue(() async {
  final file = await _file(key);
  if (await file.exists()) await file.delete();
  final tmp = File('${file.path}.tmp');
  if (await tmp.exists()) await tmp.delete();
});
