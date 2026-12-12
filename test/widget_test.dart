import 'package:app_mantenimiento/app.dart';
import 'package:app_mantenimiento/data/models/enums.dart';
import 'package:app_mantenimiento/ui/atoms/status_badge.dart';
import 'package:app_mantenimiento/ui/organisms/equipo_card.dart';
import 'package:app_mantenimiento/ui/pages/galeria_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('StatusBadge muestra la etiqueta del estado', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatusBadge.equipo(EstadoEquipo.enMantenimiento),
      ),
    ));
    expect(find.text('En mantenimiento'), findsOneWidget);
  });

  testWidgets('la galería muestra los átomos y las moléculas', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GaleriaPage()));
    expect(find.text('Galería de diseño'), findsOneWidget);
    expect(find.text('Átomos · Botón'), findsOneWidget);

    // El filtro cambia de opción al tocar un chip.
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Operativos'));
    await tester.pumpAndSettle();
    final chip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Operativos'),
    );
    expect(chip.selected, isTrue);
  });

  Future<void> abrir(WidgetTester tester, String ruta) async {
    await tester.pumpWidget(const App());
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(ruta);
    await tester.pump();
    await tester.pump();
  }

  // Deja pasar la latencia simulada del repositorio.
  Future<void> esperarRed(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('equipos carga, busca y filtra', (tester) async {
    await abrir(tester, '/equipos');
    expect(find.byType(EquipoCard), findsNothing);
    await esperarRed(tester);
    expect(find.text('Compresor industrial'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'eq-0002');
    await tester.pumpAndSettle();
    expect(find.byType(EquipoCard), findsOneWidget);
    expect(find.text('Generador eléctrico'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Operativos'));
    await tester.pumpAndSettle();
    expect(find.text('Sin equipos'), findsOneWidget);
  });

  testWidgets('editar espera la carga y rellena el formulario', (tester) async {
    await abrir(tester, '/equipos/1/editar');
    await esperarRed(tester);
    // El detalle, que queda debajo, pide sus mantenimientos después.
    await esperarRed(tester);
    expect(find.text('EQ-0001'), findsOneWidget);
    expect(find.text('Neumática'), findsOneWidget);
  });

  testWidgets('el detalle muestra los mantenimientos del equipo',
      (tester) async {
    await abrir(tester, '/equipos/1');
    await esperarRed(tester);
    expect(find.text('Cambio de filtros y revisión de presión.'),
        findsOneWidget);
  });

  testWidgets('simular error de red muestra Reintentar y se recupera',
      (tester) async {
    await abrir(tester, '/perfil');
    await esperarRed(tester);
    await tester.tap(find.text('Simular error de red'));
    await esperarRed(tester);
    for (final destino in ['Categorías', 'Mantenimientos', 'Equipos']) {
      await tester.tap(find.widgetWithText(NavigationDestination, destino));
      await tester.pumpAndSettle();
      expect(find.text('No pudimos conectar con el servidor'), findsOneWidget);
    }

    await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simular error de red'));
    await esperarRed(tester);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Equipos'));
    await tester.pumpAndSettle();
    expect(find.text('Compresor industrial'), findsOneWidget);
  });
}
