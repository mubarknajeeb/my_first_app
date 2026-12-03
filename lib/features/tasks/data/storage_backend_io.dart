import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'storage_backend.dart';

class _IoStorageBackend implements StorageBackend {
  static const MethodChannel _channel = MethodChannel(
    'com.example.my_first_app/local_storage',
  );

  Future<File> _desktopFile() async {
    final baseDir = Platform.environment['LOCALAPPDATA'] ??
        Platform.environment['APPDATA'] ??
        Platform.environment['HOME'] ??
        Directory.systemTemp.path;
    final sep = Platform.pathSeparator;
    final dir = Directory('$baseDir${sep}my_first_app');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}${sep}app_storage.json');
  }

  Future<Map<String, dynamic>> _readDesktopMap() async {
    try {
      final file = await _desktopFile();
      if (!await file.exists()) return {};
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<String?> read(String key) async {
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        return await _channel.invokeMethod<String>('getString', {'key': key});
      } on MissingPluginException {
        // Fallback for headless tests running without native host channel.
      } catch (_) {
        return null;
      }
    }
    final map = await _readDesktopMap();
    return map[key]?.toString();
  }

  @override
  Future<void> write(String key, String value) async {
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        await _channel.invokeMethod<bool>('setString', {
          'key': key,
          'value': value,
        });
        return;
      } on MissingPluginException {
        // Fallback for headless tests running without native host channel.
      } catch (_) {
        return;
      }
    }
    try {
      final map = await _readDesktopMap();
      map[key] = value;
      final file = await _desktopFile();
      await file.writeAsString(jsonEncode(map));
    } catch (_) {
      // Ignore write errors gracefully instead of crashing UI.
    }
  }
}

StorageBackend createStorageBackendImpl() => _IoStorageBackend();
