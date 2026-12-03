import 'storage_backend_stub.dart'
    if (dart.library.js_interop) 'storage_backend_web.dart'
    if (dart.library.io) 'storage_backend_io.dart';

/// Key-value persistence interface implemented per platform without external Gradle plugins.
abstract class StorageBackend {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

StorageBackend createPlatformStorageBackend() => createStorageBackendImpl();
