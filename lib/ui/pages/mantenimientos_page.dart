import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';
import 'package:app_mantenimiento/ui/templates/templates.dart';

class MantenimientosPage extends StatelessWidget {
  const MantenimientosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mantenimientos = context.watch<MantenimientosProvider>();
    final lista = mantenimientos.filtrados;
    return ListaTemplate(
      title: 'Mantenimientos',
      top: SizedBox(
        width: double.infinity,
        child: SegmentedButton<EstadoMantenimiento>(
          segments: const [
            ButtonSegment(
              value: EstadoMantenimiento.abierto,
              label: Text('Abiertos'),
            ),
            ButtonSegment(
              value: EstadoMantenimiento.cerrado,
              label: Text('Cerrados'),
            ),
          ],
          selected: {mantenimientos.filtroEstado},
          onSelectionChanged: (s) => mantenimientos.filtrarPorEstado(s.first),
        ),
      ),
      body: CargaView(
        estado: mantenimientos.estadoCarga,
        error: mantenimientos.error,
        onReintentar: mantenimientos.cargar,
        datos: () => lista.isEmpty
            ? const EstadoView.vacio(
                title: 'Sin mantenimientos',
                message: 'No hay mantenimientos en este estado.',
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                itemCount: lista.length,
                separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
                itemBuilder: (context, i) =>
                    MantenimientoCard(mantenimiento: lista[i]),
              ),
      ),
    );
  }
}
