import 'package:app_mantenimiento/core/network/network.dart';
import 'package:app_mantenimiento/core/router/router.dart';
import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/data/mock/mock.dart';
import 'package:app_mantenimiento/data/repositories/repositories.dart';
import 'package:app_mantenimiento/data/storage/token_storage.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatefulWidget {
  const App({super.key, this.tokenStorage});

  final TokenStorage? tokenStorage;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final DemoSettings _demo = DemoSettings();
  late final TokenStorage _storage =
      widget.tokenStorage ?? SecureTokenStorage();
  late final Dio _dio = crearDio(
    leerToken: _storage.leer,
    onNoAutorizado: () => _auth.sesionVencida(),
  );
  late final AuthProvider _auth = AuthProvider(
    repo: ApiConfig.usarApi
        ? ApiAuthRepository(dio: _dio)
        : MockAuthRepository(_demo, _storage),
    storage: _storage,
  )..restaurar();
  late final GoRouter _router = createRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    _dio.close();
    _demo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      demo: _demo,
      dio: _dio,
      auth: _auth,
      child: MaterialApp.router(
        title: 'Mantenimiento',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: _router,
      ),
    );
  }
}
