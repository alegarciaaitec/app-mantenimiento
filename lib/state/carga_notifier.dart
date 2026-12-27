import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:flutter/foundation.dart';

enum EstadoCarga { cargando, datos, error }

abstract class CargaNotifier<T> extends ChangeNotifier {
  EstadoCarga _estadoCarga = EstadoCarga.cargando;
  List<T> _items = const [];
  String? _error;
  bool _disposed = false;

  EstadoCarga get estadoCarga => _estadoCarga;
  List<T> get items => _items;
  String? get error => _error;

  Future<List<T>> obtener();

  Future<void> cargar({bool silencioso = false}) async {
    if (!silencioso) mostrarCargando();

    try {
      mostrarDatos(await obtener());
    } on AppException catch (e) {
      mostrarError(e.message);
    } catch (_) {
      mostrarError('Ocurrió un error inesperado.');
    }
  }

  @protected
  void mostrarCargando() {
    _estadoCarga = EstadoCarga.cargando;
    _error = null;
    notificar();
  }

  @protected
  void mostrarDatos(List<T> items) {
    _items = items;
    _error = null;
    _estadoCarga = EstadoCarga.datos;
    notificar();
  }

  @protected
  void mostrarError(String mensaje) {
    _error = mensaje;
    _estadoCarga = EstadoCarga.error;
    notificar();
  }

  @protected
  void notificar() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
