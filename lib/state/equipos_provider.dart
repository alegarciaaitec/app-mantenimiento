import 'package:app_mantenimiento/data/models/enums.dart';
import 'package:app_mantenimiento/data/models/equipo.dart';
import 'package:app_mantenimiento/data/repositories/equipos_repository.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';

class EquiposProvider extends CargaNotifier<Equipo> {
  EquiposProvider(this._repo);

  final EquiposRepository _repo;
  String _query = '';
  EstadoEquipo? _filtroEstado;

  EstadoEquipo? get filtroEstado => _filtroEstado;

  List<Equipo> get filtrados {
    final q = _query.trim().toLowerCase();
    return items.where((e) {
      final coincideEstado = _filtroEstado == null || e.estado == _filtroEstado;
      final coincideTexto =
          q.isEmpty ||
          e.nombre.toLowerCase().contains(q) ||
          e.codigo.toLowerCase().contains(q);

      return coincideEstado && coincideTexto;
    }).toList();
  }

  void buscar(String texto) {
    _query = texto;
    notifyListeners();
  }

  void filtrarPorEstado(EstadoEquipo? estado) {
    _filtroEstado = estado;
    notifyListeners();
  }

  Equipo? porId(int? id) {
    for (final e in items) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<List<Equipo>> obtener() => _repo.listar();
}
