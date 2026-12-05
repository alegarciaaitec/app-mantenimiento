import 'package:app_mantenimiento/core/errors/app_exception.dart';
import 'package:app_mantenimiento/data/mock/demo_settings.dart';

Future<T> simularRed<T>(
  DemoSettings demo,
  T Function() datos, {
  Duration latencia = const Duration(milliseconds: 600),
}) async {
  await Future<void>.delayed(latencia);
  if (demo.simuladorError) {
    throw const AppException('No pudimos conectar con el servidor');
  }
  return datos();
}
