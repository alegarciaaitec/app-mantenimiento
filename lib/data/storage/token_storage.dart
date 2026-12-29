import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorage {
  Future<String?> leer();
  Future<void> guardar(String token);
  Future<void> borrar();
}

class SecureTokenStorage implements TokenStorage {
  static const _clave = 'token';
  final _almacen = const FlutterSecureStorage();

  @override
  Future<void> borrar() => _almacen.delete(key: _clave);

  @override
  Future<void> guardar(String token) =>
      _almacen.write(key: _clave, value: token);

  @override
  Future<String?> leer() => _almacen.read(key: _clave);
}

class MemoriaTokenStorage implements TokenStorage {
  MemoriaTokenStorage([this._token]);

  String? _token;

  @override
  Future<void> borrar() async => _token = null;

  @override
  Future<void> guardar(String token) async => _token = token;

  @override
  Future<String?> leer() async => _token;
}
