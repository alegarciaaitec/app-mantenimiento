import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/data/storage/token_storage.dart';
import 'package:flutter/foundation.dart';

enum EstadoSesion { verificando, sinSesion, conSesion }

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this._repo, required this._storage});

  final AuthRepository _repo;
  final TokenStorage _storage;

  static const _vencida = 'Tu sesión venció. Inicia sesión de nuevo.';

  EstadoSesion _estado = EstadoSesion.verificando;
  Usuario? _usuario;
  String? _error;
  bool _ocupado = false;
  int _sesion = 0;

  EstadoSesion get estado => _estado;
  Usuario? get usuario => _usuario;
  String? get error => _error;

  /// `true` mientras se espera a la API (para bloquear el botón).
  bool get ocupado => _ocupado;
  bool get esAdmin => _usuario?.rol == Rol.admin;

  /// Sube en cada sesión nueva: con él se descartan los datos de la anterior.
  int get sesion => _sesion;

  Future<void> restaurar() async {
    try {
      if (await _storage.leer() == null) {
        _estado = EstadoSesion.sinSesion;
      } else {
        _entrar(await _repo.perfil());
      }
    } on AppException catch (e) {
      if (e.statusCode == 401) await _storage.borrar();
      _estado = EstadoSesion.sinSesion;
      _error = e.statusCode == 401 ? _vencida : e.message;
    } catch (_) {
      _estado = EstadoSesion.sinSesion;
    }

    notifyListeners();
  }

  Future<bool> iniciarSesion(String email, String password) =>
      _intentar(() async {
        await _storage.guardar(await _repo.login(email, password));
        _entrar(await _repo.perfil());
      });

  Future<bool> registrar({
    required String nombre,
    required String email,
    required String password,
  }) => _intentar(() async {
    await _repo.registrar(nombre: nombre, email: email, password: password);
    await _storage.guardar(await _repo.login(email, password));
    _entrar(await _repo.perfil());
  });

  Future<void> cerrarSesion() => _salir(null);

  Future<void> sesionVencida() async {
    if (_estado == EstadoSesion.conSesion) await _salir(_vencida);
  }

  void _entrar(Usuario usuario) {
    _usuario = usuario;
    _estado = EstadoSesion.conSesion;
    _error = null;
    _sesion++;
  }

  Future<void> _salir(String? aviso) async {
    _estado = EstadoSesion.sinSesion;
    _usuario = null;
    _error = aviso;
    notifyListeners();
    await _storage.borrar();
  }

  Future<bool> _intentar(Future<void> Function() accion) async {
    _ocupado = true;
    _error = null;
    notifyListeners();
    try {
      await accion();
      return true;
    } on AppException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Ocurrió un error inesperado.';
    } finally {
      _ocupado = false;
      notifyListeners();
    }
    return false;
  }
}
