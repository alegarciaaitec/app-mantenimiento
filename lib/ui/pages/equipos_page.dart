import 'package:app_mantenimiento/state/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';
import 'package:app_mantenimiento/ui/templates/templates.dart';

class EquiposPage extends StatefulWidget {
  const EquiposPage({super.key});

  @override
  State<EquiposPage> createState() => _EquiposPageState();
}

class _EquiposPageState extends State<EquiposPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_alDesplazar);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _alDesplazar() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      context.read<EquiposProvider>().cargarMas();
    }
  }

  @override
  Widget build(BuildContext context) {
    final equipos = context.watch<EquiposProvider>();
    final lista = equipos.items;
    final esAdmin = context.select<AuthProvider, bool>((a) => a.esAdmin);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scroll.hasClients &&
          _scroll.position.maxScrollExtent == 0 &&
          equipos.hayMas) {
        equipos.cargarMas();
      }
    });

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
        datos: () => lista.isEmpty
            ? const EstadoView.vacio(
                title: 'Sin equipos',
                message: 'Ningún equipo coincide con la búsqueda o el filtro.',
              )
            : RefreshIndicator(
                onRefresh: () => equipos.cargar(silencioso: true),
                child: ListView.separated(
                  controller: _scroll,
                  physics: AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, 88),
                  itemCount: lista.length + (_hayPie(equipos) ? 1 : 0),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: Spacing.sm),
                  itemBuilder: (context, i) {
                    if (i == lista.length) return _PieDeLista(equipos);
                    return EquipoCard(
                      equipo: lista[i],
                      onTap: () => context.push('/equipos/${lista[i].id}'),
                    );
                  },
                ),
              ),
      ),
    );
  }

  bool _hayPie(EquiposProvider e) => e.cargandoMas || e.errorMas != null;
}

class _PieDeLista extends StatelessWidget {
  const _PieDeLista(this.equipos);

  final EquiposProvider equipos;

  @override
  Widget build(BuildContext context) {
    if (equipos.cargandoMas) {
      return Padding(
        padding: EdgeInsets.all(Spacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        Text(
          equipos.errorMas ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: equipos.cargarMas, child: Text('Reintentar')),
      ],
    );
  }
}
