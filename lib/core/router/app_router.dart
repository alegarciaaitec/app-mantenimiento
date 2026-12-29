import 'package:app_mantenimiento/core/router/router.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/pages/pages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:app_mantenimiento/ui/templates/templates.dart';

/// Rutas de la app. Las pantallas de detalle y formulario usan el navegador
/// raíz (`parentNavigatorKey`) para tapar la barra de navegación inferior.
GoRouter createRouter(AuthProvider auth) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (_, state) => redirigir(
      estado: auth.estado, 
      esAdmin: auth.esAdmin, 
      ruta: state.uri.path
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/registro', builder: (_, _) => const RegistroPage()),
      GoRoute(path: '/galeria', builder: (_, _) => const GaleriaPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/equipos',
                builder: (_, _) => const EquiposPage(),
                routes: [
                  // 'nuevo' va antes que ':id' para que no lo capture.
                  GoRoute(
                    path: 'nuevo',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const EquipoFormPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) => EquipoDetallePage(
                      id: int.tryParse(s.pathParameters['id']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'mantenimiento',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => AbrirMantenimientoPage(
                          equipoId: int.tryParse(s.pathParameters['id']!),
                        ),
                      ),
                      GoRoute(
                        path: 'editar',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => EquipoFormPage(
                          id: int.tryParse(s.pathParameters['id']!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/categorias', 
              builder: (_, _) => const CategoriasPage(),
              routes: [
                GoRoute(
                  path: 'nueva',
                  parentNavigatorKey: rootKey,
                  builder: (_, _) => CategoriaFormPage(),
                ),
                GoRoute(
                  path: ':id/editar',
                  parentNavigatorKey: rootKey,
                  builder: (_, s) => CategoriaFormPage(
                    id: int.tryParse(s.pathParameters['id']!)
                  ),
                )
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/mantenimientos',
              builder: (_, _) => const MantenimientosPage(),
              routes: [
                GoRoute(
                  path: ':id/cerrar',
                  parentNavigatorKey: rootKey,
                  builder: (_, s) => CerrarMantenimientoPage(
                    id: int.tryParse(s.pathParameters['id']!),
                  ),
                ),
              ]
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/perfil', builder: (_, _) => const PerfilPage()),
          ]),
        ],
      ),
    ],
  );
}
