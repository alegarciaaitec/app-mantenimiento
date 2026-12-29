import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AbrirMantenimientoPage extends StatefulWidget {
  const AbrirMantenimientoPage({super.key, this.equipoId});

  final int? equipoId;

  @override
  State<AbrirMantenimientoPage> createState() => _AbrirMantenimientoPageState();
}

class _AbrirMantenimientoPageState extends State<AbrirMantenimientoPage> {
  final _formKey = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  late Future<Equipo> _futuro;
  TipoMantenimiento _tipo = TipoMantenimiento.preventivo;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  void _cargar() {
    final id = widget.equipoId;
    _futuro = id == null
        ? Future.error(const AppException('El equipo no existe'))
        : context.read<EquiposProvider>().obtenerPorId(id);
  }

  Future<void> _abrir(Equipo equipo) async {
    if (!_formKey.currentState!.validate()) return;
    final confirmado = await showConfirmDialog(
      context,
      title: '¿Abrir mantenimiento?',
      message: 'El equipo «${equipo.nombre}» pasará a En mantenimiento.',
      confirmLabel: 'Abrir',
    );
    if (!confirmado || !mounted) return;
    setState(() => _guardando = true);
    final mantenimientos = context.read<MantenimientosProvider>();
    final equipos = context.read<EquiposProvider>();
    try {
      await mantenimientos.abrir(
        equipoId: equipo.id,
        tipo: _tipo,
        descripcion: _descripcion.text,
      );
      if (!mounted) return;
      showAppSnackBar(context, 'Mantenimiento abierto');
      context.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      // 409: alguien lo abrió antes. Se explica y no se pierde lo escrito.
      setState(() => _guardando = false);
      showAppSnackBar(context, e.message);
    } finally {
      // El estado del equipo lo cambió (o ya lo había cambiado) el servidor.
      equipos.cargar(silencioso: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Abrir mantenimiento')),
      body: FutureBuilder<Equipo>(
        future: _futuro,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.error case final error?) {
            return EstadoView.error(
              message: error is AppException
                  ? error.message
                  : 'Ocurrió un error inesperado.',
              onAction: () => setState(_cargar),
            );
          }
          final equipo = snap.data!;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(Spacing.lg),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.lg,
                  children: [
                    EquipoCard(equipo: equipo),
                    SegmentedButton<TipoMantenimiento>(
                      segments: [
                        for (final t in TipoMantenimiento.values)
                          ButtonSegment(value: t, label: Text(t.label)),
                      ],
                      selected: {_tipo},
                      onSelectionChanged: (s) => setState(() => _tipo = s.first),
                    ),
                    AppTextField(
                      label: 'Descripción',
                      controller: _descripcion,
                      maxLines: 3,
                      // Mismas reglas que CreateMantenimientoDto.
                      validator: (v) {
                        final texto = v?.trim() ?? '';
                        if (texto.isEmpty) return 'Este campo es obligatorio';
                        if (texto.length > 500) return 'Máximo 500 caracteres';
                        return null;
                      },
                    ),
                    AppButton(
                      label: _guardando ? 'Abriendo…' : 'Abrir mantenimiento',
                      icon: Icons.build,
                      onPressed: _guardando ? null : () => _abrir(equipo),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
