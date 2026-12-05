import 'package:app_mantenimiento/data/models/categoria.dart';
import 'package:app_mantenimiento/data/repositories/categorias_repository.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';

class CategoriasProvider extends CargaNotifier<Categoria> {
  CategoriasProvider(this._repo);

  final CategoriasRepository _repo;

  @override
  Future<List<Categoria>> obtener() => _repo.listar();
}
