import 'package:app_mantenimiento/core/network/network.dart';
import 'package:app_mantenimiento/data/mock/mock.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.child, required this.demo, required this.dio, required this.auth});
  final DemoSettings demo;
  final Dio dio;
  final AuthProvider auth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: auth,
      child: child,
      builder: (context, child) => MultiProvider(
        key: ValueKey(auth.sesion),
        providers: [
          ChangeNotifierProvider.value(value: demo),
          ChangeNotifierProvider.value(value: auth),
          Provider<Dio>.value(value: dio),
          Provider<EquiposRepository>(
            create: (c) => ApiConfig.usarApi
                ? ApiEquiposRepository(c.read<Dio>())
                : MockEquiposRepository(c.read<DemoSettings>()),
          ),
          Provider<MantenimientosRepository>(
            create: (c) => ApiConfig.usarApi
                ? ApiMantenimientosRepository(c.read<Dio>())
                : MockMantenimientosRepository(
                    c.read<DemoSettings>(),
                    c.read<EquiposRepository>() as MockEquiposRepository
                  ),
          ),
          Provider<CategoriasRepository>(
            create: (c) => ApiConfig.usarApi
                ? ApiCategoriasRepository(c.read<Dio>())
                : MockCategoriasRepository(c.read<DemoSettings>()),
          ),
          ChangeNotifierProvider(
            create: (c) => EquiposProvider(c.read<EquiposRepository>())..cargar(),
          ),
          ChangeNotifierProvider(
            create: (c) =>
                CategoriasProvider(c.read<CategoriasRepository>())..cargar(),
          ),
          ChangeNotifierProvider(
            create: (c) =>
                MantenimientosProvider(c.read<MantenimientosRepository>())
                  ..cargar(),
          ),
        ],
        child: child,
      ),
    );
  }
}
