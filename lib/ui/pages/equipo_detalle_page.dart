import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';

class EquipoDetallePage extends StatefulWidget {
  const EquipoDetallePage({super.key, required this.id});

  final int? id;

  @override
  State<EquipoDetallePage> createState() => _EquipoDetallePageState();
}

class _EquipoDetallePageState extends State<EquipoDetallePage> {
  late Future<(Equipo, List<Mantenimiento>)> _futuro;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    final id = widget.id;
    final equipos = context.read<EquiposProvider>();
    final mantenimientos = context.read<MantenimientosProvider>();
    _futuro = id == null
        ? Future.error(
            const AppException('El equipo no existe', statusCode: 404),
          )
        : () async {
            final equipo = await equipos.obtenerPorId(id);
            return (equipo, await mantenimientos.historial(id));
          }();
  }

  Future<void> _ir(String ruta) async {
    await context.push(ruta);
    // Al volver del formulario se vuelve a pedir el equipo (pudo cambiar).
    if (mounted) setState(_cargar);
  }

  Future<void> _eliminar(Equipo e) async {
    final confirmado = await showConfirmDialog(
      context,
      title: '¿Eliminar equipo?',
      message: 'Se eliminará «${e.nombre}». Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
    );
    if (!confirmado || !mounted) return;
    try {
      await context.read<EquiposProvider>().eliminar(e.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Equipo eliminado');
      context.pop();
    } on AppException catch (ex) {
      // Un 409: el equipo tiene mantenimientos y la API no lo borra.
      if (mounted) showAppSnackBar(context, ex.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(Equipo, List<Mantenimiento>)>(
      future: _futuro,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text('Detalle del equipo')),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final error = snap.error;
        if (error != null) {
          final noExiste = error is AppException && error.statusCode == 404;
          return Scaffold(
            appBar: AppBar(title: Text('Detalle del equipo')),
            body: noExiste
                ? EstadoView(
                    icon: Icons.search_off,
                    title: 'Equipo no encontrado',
                    message: 'Puede que haya sido eliminado',
                  )
                : EstadoView.error(
                    message: error is AppException
                        ? error.message
                        : 'Ocurrio un error inesperado.',
                    onAction: () => setState(_cargar),
                  ),
          );
        }
        final (equipo, historial) = snap.data!;
        return _contenido(context, equipo, historial);
      },
    );
  }

  Widget _contenido(
    BuildContext context, 
    Equipo equipo,
    List<Mantenimiento> historial
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final esAdmin = context.select<AuthProvider, bool>((a) => a.esAdmin);

    Widget dato(String etiqueta, String? valor) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            etiqueta,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Text(valor ?? '—', style: theme.textTheme.bodyLarge)),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del equipo'),
        actions: [
          if (esAdmin) ...[
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: () => _ir('/equipos/${equipo.id}/editar'),
            ),
            IconButton(
              tooltip: 'Eliminar',
              onPressed: () => _eliminar(equipo),
              icon: Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Text(
            equipo.codigo,
            style: theme.textTheme.labelLarge?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(equipo.nombre, style: theme.textTheme.headlineSmall),
          const SizedBox(height: Spacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge.equipo(equipo.estado),
          ),
          const SizedBox(height: Spacing.xl),
          Column(
            spacing: Spacing.md,
            children: [
              dato('Categoría', equipo.categoria.nombre),
              dato('Marca', equipo.marca),
              dato('Ubicación', equipo.ubicacion),
            ],
          ),
          const SizedBox(height: Spacing.xl),
          Text('Mantenimientos', style: theme.textTheme.titleLarge),
          const SizedBox(height: Spacing.md),
          if (historial.isEmpty)
            Text(
              'Éste equipo aún no tiene mantenimientos.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            )
          else
            Column(
              spacing: Spacing.sm,
              children: [
                for (final m in historial) 
                  MantenimientoCard(
                    mantenimiento: m,
                    onTap: m.estado == EstadoMantenimiento.abierto ?
                           () => _ir('/matenimientos/${m.id}/cerrar') :
                           null,
                  ),
              ],
            ),
          const SizedBox(height: Spacing.xl),
          if (equipo.estado == EstadoEquipo.operativo)
            AppButton(
              label: 'Abrir mantenimiento',
              icon: Icons.build,
              style: AppButtonStyle.tonal,
              onPressed: () => _ir('/equipos/${equipo.id}/mantenimiento'),
            )
          else
            Text(
              'Para abrir otro, primero cierrar el mantenimiento abierto',
              style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)
            ),
        ],
      ),
    );
  }
}
