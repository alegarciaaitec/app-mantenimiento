import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/core/network/network.dart';
import 'package:app_mantenimiento/data/mock/mock.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/data/repositories/simulated_network.dart';
import 'package:dio/dio.dart';

abstract class MantenimientosRepository {
  Future<Pagina<Mantenimiento>> listar({
    int page = 1,
    int limit = 10,
    int? equipoId,
    EstadoMantenimiento? estado,
  });
  Future<Mantenimiento> obtener(int id);
  Future<Mantenimiento> abrir({
    required int equipoId,
    required TipoMantenimiento tipo,
    required String descripcion,
  });
  Future<Mantenimiento> cerrar(int id, {double? costo, String? observaciones});
}

class ApiMantenimientosRepository implements MantenimientosRepository {
  ApiMantenimientosRepository(this._dio);

  final Dio _dio;

  @override
  Future<Pagina<Mantenimiento>> listar({
    int page = 1,
    int limit = 10,
    int? equipoId,
    EstadoMantenimiento? estado,
  }) =>
      llamarApi(() async {
        final r = await _dio.get<Map<String, dynamic>>(
          '/mantenimientos',
          queryParameters: {
            'page': page,
            'limit': limit,
            'equipoId': ?equipoId,
            'estado': ?estado?.api,
          },
        );
        return Pagina.fromJson(r.data!, Mantenimiento.fromJson);
      });

  @override
  Future<Mantenimiento> obtener(int id) => llamarApi(() async {
        final r = await _dio.get<Map<String, dynamic>>('/mantenimientos/$id');
        return Mantenimiento.fromJson(r.data!);
      });

  @override
  Future<Mantenimiento> abrir({
    required int equipoId,
    required TipoMantenimiento tipo,
    required String descripcion,
  }) =>
      llamarApi(() async {
        final r = await _dio.post<Map<String, dynamic>>(
          '/mantenimientos',
          data: {
            'equipoId': equipoId,
            'tipo': tipo.api,
            'descripcion': descripcion.trim(),
          },
        );
        return Mantenimiento.fromJson(r.data!);
      });

  @override
  Future<Mantenimiento> cerrar(
    int id, {
    double? costo,
    String? observaciones,
  }) =>
      llamarApi(() async {
        final texto = observaciones?.trim() ?? '';
        final r = await _dio.patch<Map<String, dynamic>>(
          '/mantenimientos/$id/cerrar',
          // La fecha y el estado los pone el servidor.
          data: {
            'costo': ?costo,
            if (texto.isNotEmpty) 'observaciones': texto,
          },
        );
        return Mantenimiento.fromJson(r.data!);
      });
}

/// Datos falsos que se portan como la API: comparten la "base de datos" del
/// repositorio falso de equipos, porque abrir y cerrar cambia el equipo.
class MockMantenimientosRepository implements MantenimientosRepository {
  MockMantenimientosRepository(this._demo, this._equipos);

  final DemoSettings _demo;
  final MockEquiposRepository _equipos;

  List<Mantenimiento> get _datos => _equipos.mantenimientos;

  @override
  Future<Pagina<Mantenimiento>> listar({
    int page = 1,
    int limit = 10,
    int? equipoId,
    EstadoMantenimiento? estado,
  }) =>
      simularRed(_demo, () {
        final coinciden = _datos
            .where((m) =>
                (equipoId == null || m.equipo.id == equipoId) &&
                (estado == null || m.estado == estado))
            .map(_alDia)
            .toList()
          ..sort((a, b) => b.id.compareTo(a.id)); // los más nuevos primero
        return Pagina(
          items: coinciden.skip((page - 1) * limit).take(limit).toList(),
          total: coinciden.length,
          pagina: page,
          limite: limit,
          totalPaginas: (coinciden.length / limit).ceil(),
        );
      });

  @override
  Future<Mantenimiento> obtener(int id) =>
      simularRed(_demo, () => _alDia(_buscar(id)));

  @override
  Future<Mantenimiento> abrir({
    required int equipoId,
    required TipoMantenimiento tipo,
    required String descripcion,
  }) =>
      simularRed(_demo, () {
        final equipo = _equipos.buscar(equipoId);
        if (equipo.estado == EstadoEquipo.enMantenimiento) {
          throw const AppException(
            'El equipo ya está en mantenimiento',
            statusCode: 409,
          );
        }
        _equipos.cambiarEstado(equipoId, EstadoEquipo.enMantenimiento);
        final nuevo = Mantenimiento(
          id: _datos.fold(0, (max, m) => m.id > max ? m.id : max) + 1,
          equipo: EquipoResumen.de(_equipos.buscar(equipoId)),
          tipo: tipo,
          descripcion: descripcion.trim(),
          estado: EstadoMantenimiento.abierto,
          fechaInicio: DateTime.now(),
        );
        _datos.add(nuevo);
        return nuevo;
      });

  @override
  Future<Mantenimiento> cerrar(
    int id, {
    double? costo,
    String? observaciones,
  }) =>
      simularRed(_demo, () {
        final m = _buscar(id);
        if (m.estado == EstadoMantenimiento.cerrado) {
          throw const AppException(
            'El mantenimiento ya está cerrado',
            statusCode: 409,
          );
        }
        _equipos.cambiarEstado(m.equipo.id, EstadoEquipo.operativo);
        final cerrado = Mantenimiento(
          id: m.id,
          equipo: EquipoResumen.de(_equipos.buscar(m.equipo.id)),
          tipo: m.tipo,
          descripcion: m.descripcion,
          estado: EstadoMantenimiento.cerrado,
          costo: costo ?? m.costo,
          observaciones: observaciones?.trim(),
          fechaInicio: m.fechaInicio,
          fechaCierre: DateTime.now(),
        );
        _datos[_datos.indexOf(m)] = cerrado;
        return cerrado;
      });

  Mantenimiento _buscar(int id) => _datos.firstWhere(
        (m) => m.id == id,
        orElse: () => throw AppException(
          'El mantenimiento $id no existe',
          statusCode: 404,
        ),
      );

  /// Como la API: el equipo viaja con su estado ACTUAL.
  Mantenimiento _alDia(Mantenimiento m) => Mantenimiento(
        id: m.id,
        equipo: EquipoResumen.de(_equipos.buscar(m.equipo.id)),
        tipo: m.tipo,
        descripcion: m.descripcion,
        estado: m.estado,
        costo: m.costo,
        observaciones: m.observaciones,
        fechaInicio: m.fechaInicio,
        fechaCierre: m.fechaCierre,
      );
}
