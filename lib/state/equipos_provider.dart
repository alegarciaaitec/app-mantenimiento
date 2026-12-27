import 'dart:async';

import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';

class EquiposProvider extends CargaNotifier<Equipo> {
  EquiposProvider(
    this._repo, {
    this.limite = 10,
    this.espera = const Duration(milliseconds: 400),
  });

  final EquiposRepository _repo;
  final int limite;
  final Duration espera;

  String _busqueda = '';
  EstadoEquipo? _filtroEstado;
  int? _filtroCategoriaId;
  int _pagina = 1;
  int _total = 0;
  bool _hayMas = false;
  bool _cargandoMas = false;
  String? _errorMas;
  int _consulta = 0;
  Timer? _temporizador;

  String get busqueda => _busqueda;
  EstadoEquipo? get filtroEstado => _filtroEstado;
  int? get filtradoCategoriaId => _filtroCategoriaId;

  int get total => _total;
  bool get hayMas => _hayMas;
  bool get cargandoMas => _cargandoMas;
  String? get errorMas => _errorMas;

  Future<Pagina<Equipo>> _consultar(int pagina) => _repo.listar(
    page: pagina,
    limit: limite,
    search: _busqueda,
    categoriaId: _filtroCategoriaId,
    estado: _filtroEstado,
  );

  @override
  Future<List<Equipo>> obtener() async => (await _consultar(1)).items;

  @override
  Future<void> cargar({bool silencioso = false}) async {
    final mia = ++_consulta;
    _cargandoMas = false;
    _errorMas = null;
    if (!silencioso) mostrarCargando();
    try {
      final r = await _consultar(1);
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

  Future<void> cargarMas() async {
    if (!_hayMas || _cargandoMas || estadoCarga != EstadoCarga.datos) return;
    final mia = _consulta;
    _cargandoMas = true;
    _errorMas = null;
    notificar();
    try {
      final r = await _consultar(_pagina + 1);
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
    _errorMas = mensaje;
    notificar();
  }

  void buscar(String texto) {
    _busqueda = texto.trim();
    _temporizador?.cancel();
    _temporizador = Timer(espera, cargar);
  }

  void filtrarPorEstado(EstadoEquipo? estado) {
    _filtroEstado = estado;
    _temporizador?.cancel();
    cargar();
  }

  void filtrarPorCategoria(int? categoriaId) {
    _filtroCategoriaId = categoriaId;
    _temporizador?.cancel();
    cargar();
  }

  Future<Equipo> obtenerPorId(int id) => _repo.obtener(id);

  Future<void> crear({
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  }) async {
    await _repo.crear(
      codigo: codigo,
      nombre: nombre,
      marca: marca,
      ubicacion: ubicacion,
      categoriaId: categoriaId,
    );
    await cargar(silencioso: true);
  }

  Future<void> actualizar(
    int id, {
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  }) async {
    await _repo.actualizar(
      id,
      codigo: codigo,
      nombre: nombre,
      marca: marca,
      ubicacion: ubicacion,
      categoriaId: categoriaId,
    );
    await cargar(silencioso: true);
  }

  Future<void> eliminar(int id) async {
    await _repo.eliminar(id);
    await cargar(silencioso: true);
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    super.dispose();
  }
}
