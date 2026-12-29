import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/core/utils/utils.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CerrarMantenimientoPage extends StatefulWidget {
  const CerrarMantenimientoPage({super.key, this.id});

  final int? id;

  @override
  State<CerrarMantenimientoPage> createState() =>
      _CerrarMantenimientoPageState();
}

class _CerrarMantenimientoPageState extends State<CerrarMantenimientoPage> {
  final _formKey = GlobalKey<FormState>();
  final _costo = TextEditingController();
  final _observaciones = TextEditingController();
  late Future<Mantenimiento> _futuro;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _costo.dispose();
    _observaciones.dispose();
    super.dispose();
  }

  void _cargar() {
    final id = widget.id;
    _futuro = id == null
        ? Future.error(const AppException('El mantenimiento no existe'))
        : context.read<MantenimientosProvider>().obtenerPorId(id);
  }

  Future<void> _cerrar(Mantenimiento m) async {
    if (!_formKey.currentState!.validate()) return;
    final costo = leerCosto(_costo.text);
    final volvera = '«${m.equipo.nombre}» volverá a Operativo.';
    final confirmado = await showConfirmDialog(
      context,
      title: '¿Cerrar mantenimiento?',
      message: costo == null
          ? volvera
          : 'Se registrará un costo de ${formatMoneda(costo)} y $volvera',
      confirmLabel: 'Cerrar',
    );
    if (!confirmado || !mounted) return;
    setState(() => _guardando = true);
    final mantenimientos = context.read<MantenimientosProvider>();
    final equipos = context.read<EquiposProvider>();
    try {
      await mantenimientos.cerrar(
        m.id,
        costo: costo,
        observaciones: _observaciones.text,
      );
      if (!mounted) return;
      showAppSnackBar(context, 'Mantenimiento cerrado');
      context.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      showAppSnackBar(context, e.message);
    } finally {
      equipos.cargar(silencioso: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cerrar mantenimiento')),
      body: FutureBuilder<Mantenimiento>(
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
          final m = snap.data!;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(Spacing.lg),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.lg,
                  children: [
                    MantenimientoCard(mantenimiento: m),
                    if (m.estado == EstadoMantenimiento.cerrado)
                      const Text('Este mantenimiento ya está cerrado.')
                    else ...[
                      AppTextField(
                        label: 'Costo',
                        controller: _costo,
                        helper: 'Opcional. Máximo 2 decimales.',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: validarCosto,
                      ),
                      AppTextField(
                        label: 'Observaciones',
                        controller: _observaciones,
                        maxLines: 3,
                        validator: (v) => (v?.trim().length ?? 0) > 500
                            ? 'Máximo 500 caracteres'
                            : null,
                      ),
                      AppButton(
                        label: _guardando ? 'Cerrando…' : 'Cerrar mantenimiento',
                        icon: Icons.check,
                        onPressed: _guardando ? null : () => _cerrar(m),
                      ),
                    ],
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
