import 'storage_backend.dart';

class _MemoryOnlyStorageBackend implements StorageBackend {
  final Map<String, String> _store = {};

  @override
  Future<String?> read(String key) async => _store[key];

  @override
  Future<void> write(String key, String value) async {
    _store[key] = value;
  }
}

StorageBackend createStorageBackendImpl() => _MemoryOnlyStorageBackend();
