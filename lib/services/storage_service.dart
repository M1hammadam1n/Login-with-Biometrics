import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class SecureStorageClient {
  Future<void> write({required String key, required String value});

  Future<String?> read({required String key});

  Future<void> delete({required String key});
}

class FlutterSecureStorageClient implements SecureStorageClient {
  FlutterSecureStorageClient({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<void> write({required String key, required String value}) {
    return _storage.write(key: key, value: value);
  }

  @override
  Future<String?> read({required String key}) {
    return _storage.read(key: key);
  }

  @override
  Future<void> delete({required String key}) {
    return _storage.delete(key: key);
  }
}

class StorageService {
  StorageService({SecureStorageClient? client})
    : _client = client ?? FlutterSecureStorageClient();

  static const String authTokenKey = 'auth_token';

  final SecureStorageClient _client;

  Future<void> saveToken(String token) {
    return _client.write(key: authTokenKey, value: token);
  }

  Future<String?> readToken() {
    return _client.read(key: authTokenKey);
  }

  Future<void> deleteToken() {
    return _client.delete(key: authTokenKey);
  }
}
