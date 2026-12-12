import 'package:app_mantenimiento/data/mock/demo_settings.dart';
import 'package:app_mantenimiento/data/mock/mock_data.dart';
import 'package:app_mantenimiento/data/models/mantenimiento.dart';
import 'package:app_mantenimiento/data/repositories/simulated_network.dart';

abstract class MantenimientosRepository {
  Future<List<Mantenimiento>> listar();
}

class MockMantenimientosRepository implements MantenimientosRepository {
  MockMantenimientosRepository(this._demo);

  final DemoSettings _demo;

  @override
  Future<List<Mantenimiento>> listar() =>
      simularRed(_demo, () => mantenimientosMock);
}
