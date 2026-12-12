import 'package:app_mantenimiento/core/theme/spacing.dart';
import 'package:app_mantenimiento/state/carga_notifier.dart';
import 'package:app_mantenimiento/ui/organisms/estado_view.dart';
import 'package:app_mantenimiento/ui/organisms/skeleton_card.dart';
import 'package:material_ui/material_ui.dart';

class CargaView extends StatelessWidget {
  const CargaView({
    super.key,
    required this.estado,
    this.error,
    required this.onReintentar,
    required this.datos,
  });

  final EstadoCarga estado;
  final String? error;
  final VoidCallback onReintentar;
  final Widget Function() datos;

  @override
  Widget build(BuildContext context) {
    return switch (estado) {
      EstadoCarga.cargando => ListView.separated(
        padding: EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg),
        itemCount: 5,
        separatorBuilder: (_, _) => SizedBox(height: Spacing.sm,), 
        itemBuilder: (_, _) => SkeletonCard(), 
      ),
      EstadoCarga.error => EstadoView.error(
        message: error ?? 'Revisa tu conexión e inténtalo de nuevo.',
        onAction: onReintentar,
      ),
      EstadoCarga.datos => datos(),
    };
  }
}
