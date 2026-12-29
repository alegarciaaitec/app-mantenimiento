import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/core/network/network.dart';
import 'package:app_mantenimiento/data/mock/mock.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/data/storage/token_storage.dart';
import 'package:dio/dio.dart';

const _credencialesMalas = AppException(
  'Correo o contraseña incorrectos.',
  statusCode: 401,
);
const _correoRepetido = AppException(
  'Ese correo ya está registrado',
  statusCode: 409,
);

abstract class AuthRepository {
  Future<String> login(String email, String password);

  Future<void> registrar({
    required String nombre,
    required String email,
    required String password,
  });

  Future<Usuario> perfil();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this._dio});

  final Dio _dio;

  @override
  Future<String> login(String email, String password) async {
    try {
      return await llamarApi(() async {
        final r = await _dio.post<Map<String, dynamic>>(
          '/auth/login',
          data: {'email': email.trim(), 'password': password},
        );
        return r.data!['accessToken'] as String;
      });
    } on AppException catch (e) {
      if (e.statusCode == 401) throw _credencialesMalas;
      rethrow;
    }
  }

  @override
  Future<void> registrar({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      await llamarApi(
        () => _dio.post<dynamic>(
          '/auth/register',
          data: {
            'nombre': nombre.trim(),
            'email': email.trim(),
            'password': password,
          },
        ),
      );
    } on AppException catch (e) {
      if (e.statusCode == 409) throw _correoRepetido;
      rethrow;
    }
  }

  @override
  Future<Usuario> perfil() => llamarApi(() async {
    final r = await _dio.get<Map<String, dynamic>>('/auth/me');
    return Usuario.fromJson(r.data!);
  });
}

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._demo, this._storage);

  final DemoSettings _demo;
  final TokenStorage _storage;
  final _cuentas = <String, ({String clave, Rol rol})>{
    'admin@aitec.edu.ec': (clave: '123456', rol: Rol.admin),
    'tecnico@aitec.edu.ec': (clave: '123456', rol: Rol.tecnico),
  };

  static const _prefijo = 'demo:';

  @override
  Future<String> login(String email, String password) =>
      simularRed(_demo, () {
        final correo = email.trim();
        if (_cuentas[correo]?.clave != password) throw _credencialesMalas;
        return '$_prefijo$correo';
      });

  @override
  Future<void> registrar({
    required String nombre,
    required String email,
    required String password,
  }) =>
      simularRed(_demo, () {
        final correo = email.trim();
        if (_cuentas.containsKey(correo)) throw _correoRepetido;
        _cuentas[correo] = (clave: password, rol: Rol.tecnico);
      });

  @override
  Future<Usuario> perfil() async {
    final token = await _storage.leer() ?? '';
    return simularRed(_demo, () {
      final correo = token.replaceFirst(_prefijo, '');
      final cuenta = _cuentas[correo];
      if (cuenta == null) {
        throw const AppException(
          'Tu sesión venció. Inicia sesión de nuevo.',
          statusCode: 401,
        );
      }
      return Usuario(id: 1, email: correo, rol: cuenta.rol);
    });
  }
}

