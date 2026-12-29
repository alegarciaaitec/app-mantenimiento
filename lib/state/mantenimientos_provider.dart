import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/state/lista_paginada_notifier.dart';

class MantenimientosProvider extends ListaPaginadaNotifier<Mantenimiento> {
  MantenimientosProvider(this._repo, {this.limite = 10});

  final MantenimientosRepository _repo;
  final int limite;
  EstadoMantenimiento _filtroEstado = EstadoMantenimiento.abierto;

  EstadoMantenimiento get filtroEstado => _filtroEstado;

  @override
  Future<Pagina<Mantenimiento>> consultar(int pagina) =>
      _repo.listar(page: pagina, limit: limite, estado: _filtroEstado);

  void filtrarPorEstado(EstadoMantenimiento estado) {
    _filtroEstado = estado;
    cargar();
  }

  /// El historial de un equipo (para su detalle).
  // shortcut: solo la primera página de 100; paginar si un equipo pasa de ahí.
  Future<List<Mantenimiento>> historial(int equipoId) async =>
      (await _repo.listar(equipoId: equipoId, limit: 100)).items;

  Future<Mantenimiento> obtenerPorId(int id) => _repo.obtener(id);

  // Si la API rechaza (409), la AppException sube a la pantalla. La lista se
  // refresca en ambos casos: un 409 significa que lo que se veía era viejo.

  Future<void> abrir({
    required int equipoId,
    required TipoMantenimiento tipo,
    required String descripcion,
  }) async {
    try {
      await _repo.abrir(
        equipoId: equipoId,
        tipo: tipo,
        descripcion: descripcion,
      );
    } finally {
      await cargar(silencioso: true);
    }
  }

  Future<void> cerrar(int id, {double? costo, String? observaciones}) async {
    try {
      await _repo.cerrar(id, costo: costo, observaciones: observaciones);
    } finally {
      await cargar(silencioso: true);
    }
  }
}

