import 'package:app_mantenimiento/data/mock/demo_settings.dart';
import 'package:app_mantenimiento/data/mock/mock_data.dart';
import 'package:app_mantenimiento/data/models/categoria.dart';
import 'package:app_mantenimiento/data/repositories/simulated_network.dart';

abstract class CategoriasRepository {
  Future<List<Categoria>> listar();
}

class MockCategoriasRepository implements CategoriasRepository {
  MockCategoriasRepository(this._demo);

  final DemoSettings _demo;

  @override
  Future<List<Categoria>> listar() => simularRed(_demo, () => categoriasMock);
}
