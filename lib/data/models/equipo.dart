import 'categoria.dart';
import 'enums.dart';

class Equipo {
  const Equipo({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.estado,
    required this.categoria,
    this.marca,
    this.ubicacion,
  });

  final int id;
  final String codigo;
  final String nombre;
  final String? marca;
  final String? ubicacion;
  final EstadoEquipo estado;
  final Categoria categoria;

  factory Equipo.fromJson(Map<String, dynamic> json) => Equipo(
    id: json['id'] as int,
    codigo: json['codigo'] as String,
    nombre: json['nombre'] as String,
    marca: json['marca'] as String?,
    ubicacion: json['ubicacion'] as String?,
    estado: EstadoEquipo.desdeApi(json['estado'] as String),
    categoria: Categoria.fromJson(json['categoria'] as Map<String, dynamic>),
  );
}
