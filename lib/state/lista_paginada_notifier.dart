import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';

abstract class ListaPaginadaNotifier<T> extends CargaNotifier<T> {
  int _pagina = 1;
  int _total = 0;
  bool _hayMas = false;
  bool _cargandoMas = false;
  String? _errorMas;
  int _consulta = 0;

  /// Cuántos hay en total con la búsqueda y los filtros actuales.
  int get total => _total;
  bool get hayMas => _hayMas;
  bool get cargandoMas => _cargandoMas;
  String? get errorMas => _errorMas;

  /// Cada provider dice cómo se pide una página con sus filtros.
  Future<Pagina<T>> consultar(int pagina);

  @override
  Future<List<T>> obtener() async => (await consultar(1)).items;

  /// Pide la PRIMERA página. Cada llamada es una "consulta" nueva: si llega
  /// la respuesta de una consulta anterior, se ignora.
  @override
  Future<void> cargar({bool silencioso = false}) async {
    final mia = ++_consulta;
    _cargandoMas = false;
    _errorMas = null;
    if (!silencioso) mostrarCargando();
    try {
      final r = await consultar(1);
      if (mia != _consulta) return; // llegó tarde
      _pagina = r.pagina;
      _total = r.total;
      _hayMas = r.hayMas;
      mostrarDatos(r.items);
    } on AppException catch (e) {
      if (mia == _consulta) mostrarError(e.message);
    } catch (_) {
      if (mia == _consulta) mostrarError('Ocurrió un error inesperado.');
    }
  }

  /// Pide la página siguiente y la agrega al final. No hace nada si ya está
  /// cargando, si no hay más páginas o si la lista aún no tiene datos.
  Future<void> cargarMas() async {
    if (!_hayMas || _cargandoMas || estadoCarga != EstadoCarga.datos) return;
    final mia = _consulta;
    _cargandoMas = true;
    _errorMas = null;
    notificar();
    try {
      final r = await consultar(_pagina + 1);
      if (mia != _consulta) return; // cambió la búsqueda mientras esperábamos
      _pagina = r.pagina;
      _total = r.total;
      _hayMas = r.hayMas;
      _cargandoMas = false;
      mostrarDatos([...items, ...r.items]);
    } on AppException catch (e) {
      if (mia == _consulta) _terminarConError(e.message);
    } catch (_) {
      if (mia == _consulta) _terminarConError('Ocurrió un error inesperado.');
    }
  }

  void _terminarConError(String mensaje) {
    _cargandoMas = false;
    _errorMas = mensaje; // la lista que ya se ve se conserva
    notificar();
  }
}
