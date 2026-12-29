import 'package:app_mantenimiento/state/state.dart';

String? redirigir({
  required EstadoSesion estado,
  required bool esAdmin,
  required String ruta,
}) {
  if (estado == EstadoSesion.verificando) {
    return ruta == '/splash' ? null : '/splash';
  }
  final publica = ruta == '/login' || ruta == '/registro';
  if (estado == EstadoSesion.sinSesion) return publica ? null : '/login';
  if (publica || ruta == '/splash') return '/equipos';
  final soloAdmin =
      ruta.endsWith('/nuevo') ||
      ruta.endsWith('/nueva') ||
      ruta.endsWith('/editar');
  return soloAdmin && !esAdmin ? '/equipos' : null;
}
