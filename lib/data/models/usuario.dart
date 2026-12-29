import 'package:app_mantenimiento/data/models/enums.dart';

class Usuario {
  Usuario({required this.id, required this.email, required this.rol});

  final int id;
  final String email;
  final Rol rol;

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
    id: json['sub'] as int,
    email: json['email'] as String,
    rol: Rol.desdeApi(json['rol'] as String),
  );
}
