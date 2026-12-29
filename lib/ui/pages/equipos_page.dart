import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/organisms/lista_paginada.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';
import 'package:app_mantenimiento/ui/templates/templates.dart';

class EquiposPage extends StatelessWidget {
  const EquiposPage({super.key});

  @override
  Widget build(BuildContext context) {
    final equipos = context.watch<EquiposProvider>();
    final esAdmin = context.select<AuthProvider, bool>((a) => a.esAdmin);

    return ListaTemplate(
      title: 'Equipos',
      top: Column(
        spacing: Spacing.md,
        children: [
          SearchField(hint: 'Buscar equipo', onChanged: equipos.buscar),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChipsRow<EstadoEquipo?>(
              options: const {
                null: 'Todos',
                EstadoEquipo.operativo: 'Operativos',
                EstadoEquipo.enMantenimiento: 'En mantenimiento',
              },
              selected: equipos.filtroEstado,
              onSelected: equipos.filtrarPorEstado,
            ),
          ),
        ],
      ),
      fab: !esAdmin ? null : FloatingActionButton.extended(
        heroTag: 'fab-equipos',
        onPressed: () => context.push('/equipos/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: CargaView(
        estado: equipos.estadoCarga,
        error: equipos.error,
        onReintentar: equipos.cargar,
        datos: () => equipos.items.isEmpty ?
                     EstadoView.vacio(
                      title: 'Sin equipos',
                      message: 'Ningún equipo coincide con la búsqueda o el filtro',
                     ) : 
                     ListaPaginada(
                      provider: equipos, 
                      itemBuilder: (context, e) => EquipoCard(
                        equipo: e,
                        onTap: () => context.push('/equipos/${e.id}'),  
                      )
                    ),
      ),
    );
  }
}
