import 'package:app_mantenimiento/data/mock/demo_settings.dart';
import 'package:app_mantenimiento/data/mock/mock_data.dart';
import 'package:app_mantenimiento/data/models/equipo.dart';
import 'package:app_mantenimiento/data/repositories/simulated_network.dart';

abstract class EquiposRepository {
  Future<List<Equipo>> listar();
}

class MockEquiposRepository implements EquiposRepository {
  MockEquiposRepository(this._demo);

  final DemoSettings _demo;

  @override
  Future<List<Equipo>> listar() => simularRed(_demo, () => equiposMock);
}
