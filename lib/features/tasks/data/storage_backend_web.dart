import 'dart:js_interop';

import 'storage_backend.dart';

@JS('localStorage.getItem')
external JSString? _localStorageGetItem(JSString key);

@JS('localStorage.setItem')
external void _localStorageSetItem(JSString key, JSString value);

class _WebStorageBackend implements StorageBackend {
  @override
  Future<String?> read(String key) async {
    try {
      return _localStorageGetItem(key.toJS)?.toDart;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      _localStorageSetItem(key.toJS, value.toJS);
    } catch (_) {
      // Ignore storage quota or private-mode restrictions safely.
    }
  }
}

StorageBackend createStorageBackendImpl() => _WebStorageBackend();
