import 'enums.dart';
import 'equipo.dart';

class EquipoResumen {
  const EquipoResumen({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.estado,
  });

  final int id;
  final String codigo;
  final String nombre;
  final EstadoEquipo estado;

  EquipoResumen.de(Equipo e)
    : this(id: e.id, codigo: e.codigo, nombre: e.nombre, estado: e.estado);

  factory EquipoResumen.fromJson(Map<String, dynamic> json) => EquipoResumen(
    id: json['id'] as int,
    codigo: json['codigo'] as String,
    nombre: json['nombre'] as String,
    estado: EstadoEquipo.desdeApi(json['estado'] as String),
  );
}

class Mantenimiento {
  const Mantenimiento({
    required this.id,
    required this.equipo,
    required this.tipo,
    required this.descripcion,
    required this.estado,
    required this.fechaInicio,
    this.costo,
    this.observaciones,
    this.fechaCierre,
  });

  final int id;
  final EquipoResumen equipo;
  final TipoMantenimiento tipo;
  final String descripcion;
  final EstadoMantenimiento estado;
  final double? costo;
  final String? observaciones;
  final DateTime fechaInicio;
  final DateTime? fechaCierre;

  factory Mantenimiento.fromJson(Map<String, dynamic> json) => Mantenimiento(
    id: json['id'] as int,
    equipo: EquipoResumen.fromJson(json['equipo'] as Map<String, dynamic>),
    tipo: TipoMantenimiento.desdeApi(json['tipo'] as String),
    descripcion: json['descripcion'] as String,
    estado: EstadoMantenimiento.desdeApi(json['estado'] as String),
    // El costo es decimal en la base de datos: la API lo manda como TEXTO.
    costo: json['costo'] == null
        ? null
        : double.parse(json['costo'].toString()),
    observaciones: json['observaciones'] as String?,
    // Las fechas llegan en UTC: se muestran en la hora local.
    fechaInicio: DateTime.parse(json['fechaInicio'] as String).toLocal(),
    fechaCierre: json['fechaCierre'] == null
        ? null
        : DateTime.parse(json['fechaCierre'] as String).toLocal(),
  );
}
