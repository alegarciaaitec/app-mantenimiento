import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/core/network/network.dart';
import 'package:app_mantenimiento/data/mock/mock.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/data/repositories/simulated_network.dart';
import 'package:dio/dio.dart';

abstract class EquiposRepository {
  Future<Pagina<Equipo>> listar({
    int page = 1,
    int limit = 10,
    String? search,
    int? categoriaId,
    EstadoEquipo? estado,
  });

  Future<Equipo> obtener(int id);

  Future<Equipo> crear({
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  });

  Future<Equipo> actualizar(
    int id, {
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  });

  Future<void> eliminar(int id);
}

class ApiEquiposRepository implements EquiposRepository {
  ApiEquiposRepository(this._dio);

  final Dio _dio;

  @override
  Future<Equipo> actualizar(
    int id, {
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  }) => llamarApi(() async {
    final r = await _dio.patch<Map<String, dynamic>>(
      '/equipos/$id',
      data: _cuerpo(codigo, nombre, marca, ubicacion, categoriaId),
    );
    return Equipo.fromJson(r.data!);
  });

  @override
  Future<Equipo> crear({
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  }) => 
        llamarApi(() async {
        final r = await _dio.post<Map<String, dynamic>>(
          '/equipos',
          data: _cuerpo(codigo, nombre, marca, ubicacion, categoriaId),
        );
        return Equipo.fromJson(r.data!);
      });

  @override
  Future<void> eliminar(int id) =>
      llamarApi(() => _dio.delete<dynamic>('/equipos/$id'));

  @override
  Future<Pagina<Equipo>> listar({
    int page = 1,
    int limit = 10,
    String? search,
    int? categoriaId,
    EstadoEquipo? estado,
  })  =>
      llamarApi(() async {
        final r = await _dio.get<Map<String, dynamic>>(
          '/equipos',
          // Solo viajan los filtros que tienen valor.
          queryParameters: {
            'page': page,
            'limit': limit,
            if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
            'categoriaId': ?categoriaId,
            'estado': ?estado?.api,
          },
        );
        return Pagina.fromJson(r.data!, Equipo.fromJson);
      });

  @override
  Future<Equipo> obtener(int id)  => llamarApi(() async {
        final r = await _dio.get<Map<String, dynamic>>('/equipos/$id');
        return Equipo.fromJson(r.data!);
      });

  Map<String, dynamic> _cuerpo(
    String codigo,
    String nombre,
    String? marca,
    String? ubicacion,
    int categoriaId,
  ) => {
    'codigo': codigo.trim(),
    'nombre': nombre.trim(),
    if (marca != null && marca.trim().isNotEmpty) 'marca' : marca.trim(),
    if (ubicacion != null && ubicacion.trim().isNotEmpty) 'ubicacion' : ubicacion.trim(),
    'categoriaId': categoriaId,
  };
}

class MockEquiposRepository implements EquiposRepository {
  MockEquiposRepository(this._demo);

  final DemoSettings _demo;
  final List<Equipo> _datos = [...equiposMock];
  int _siguienteId = 100;

  final List<Mantenimiento> mantenimientos = [...mantenimientosMock];

  @override
  Future<Pagina<Equipo>> listar({
    int page = 1,
    int limit = 10,
    String? search,
    int? categoriaId,
    EstadoEquipo? estado,
  }) =>
      simularRed(_demo, () {
        final q = (search ?? '').trim().toLowerCase();
        final coinciden = _datos.where((e) {
          return (estado == null || e.estado == estado) &&
              (categoriaId == null || e.categoria.id == categoriaId) &&
              (q.isEmpty ||
                  e.nombre.toLowerCase().contains(q) ||
                  e.codigo.toLowerCase().contains(q));
        }).toList();
        final inicio = (page - 1) * limit;
        return Pagina(
          items: coinciden.skip(inicio).take(limit).toList(),
          total: coinciden.length,
          pagina: page,
          limite: limit,
          totalPaginas: (coinciden.length / limit).ceil(),
        );
      });

  @override
  Future<Equipo> obtener(int id) => simularRed(_demo, () => buscar(id));

  @override
  Future<Equipo> crear({
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  }) =>
      simularRed(_demo, () {
        _validarUnico(codigo);
        final e = Equipo(
          id: _siguienteId++,
          codigo: codigo.trim(),
          nombre: nombre.trim(),
          marca: marca?.trim(),
          ubicacion: ubicacion?.trim(),
          estado: EstadoEquipo.operativo,
          categoria: _categoria(categoriaId),
        );
        _datos.add(e);
        return e;
      });

  @override
  Future<Equipo> actualizar(
    int id, {
    required String codigo,
    required String nombre,
    String? marca,
    String? ubicacion,
    required int categoriaId,
  }) =>
      simularRed(_demo, () {
        final actual = buscar(id);
        _validarUnico(codigo, ignorarId: id);
        final e = Equipo(
          id: id,
          codigo: codigo.trim(),
          nombre: nombre.trim(),
          marca: marca?.trim(),
          ubicacion: ubicacion?.trim(),
          estado: actual.estado,
          categoria: _categoria(categoriaId),
        );
        _datos[_datos.indexOf(actual)] = e;
        return e;
      });

  @override
  Future<void> eliminar(int id) => simularRed(_demo, () {
        final e = buscar(id);
        // Igual que la API: un equipo con mantenimientos no se borra (409).
        if (mantenimientosMock.any((m) => m.equipo.id == id)) {
          throw const AppException(
            'Operación no permitida: hay registros relacionados o la '
            'referencia no existe',
            statusCode: 409,
          );
        }
        _datos.remove(e);
      });

  Equipo buscar(int id) => _datos.firstWhere(
        (e) => e.id == id,
        orElse: () =>
            throw AppException('El equipo $id no existe', statusCode: 404),
      );

  void cambiarEstado(int id, EstadoEquipo estado) {
    final e = buscar(id);
    _datos[_datos.indexOf(e)] = Equipo(
      id: e.id,
      codigo: e.codigo,
      nombre: e.nombre,
      marca: e.marca,
      ubicacion: e.ubicacion,
      estado: estado,
      categoria: e.categoria,
    );
  }

  void _validarUnico(String codigo, {int? ignorarId}) {
    final repetido = _datos.any(
      (e) => e.codigo == codigo.trim() && e.id != ignorarId,
    );
    if (repetido) {
      throw const AppException(
        'Ya existe un registro con ese valor único',
        statusCode: 409,
      );
    }
  }

  Categoria _categoria(int id) => categoriasMock.firstWhere(
        (c) => c.id == id,
        orElse: () => throw const AppException(
          'Operación no permitida: hay registros relacionados o la '
          'referencia no existe',
          statusCode: 409,
        ),
      );
}

