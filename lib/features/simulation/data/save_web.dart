import 'dart:js_interop';

@JS('localStorage.getItem')
external String? _get(String key);
@JS('localStorage.setItem')
external void _put(String key, String value);
@JS('localStorage.removeItem')
external void _remove(String key);

Future<String?> readSave(String key) async => _get(key);
Future<void> writeSave(String key, String content) async => _put(key, content);
Future<void> clearSaveFile(String key) async => _remove(key);
