import 'dart:async';

import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/state/lista_paginada_notifier.dart';

class EquiposProvider extends ListaPaginadaNotifier<Equipo> {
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
  Timer? _temporizador;

  String get busqueda => _busqueda;
  EstadoEquipo? get filtroEstado => _filtroEstado;
  int? get filtradoCategoriaId => _filtroCategoriaId;

  @override
  Future<Pagina<Equipo>> consultar(int pagina) => _repo.listar(
    page: pagina,
    limit: limite,
    search: _busqueda,
    categoriaId: _filtroCategoriaId,
    estado: _filtroEstado,
  );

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
