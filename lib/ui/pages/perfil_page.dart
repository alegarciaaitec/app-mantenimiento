import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/mock/demo_settings.dart';
import '../../state/categorias_provider.dart';
import '../../state/equipos_provider.dart';
import '../../state/mantenimientos_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/status_badge.dart';
import '../organisms/confirm_dialog.dart';
import '../templates/lista_template.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Cerrar sesión?',
      message: 'Tendrás que iniciar sesión de nuevo para continuar.',
      confirmLabel: 'Cerrar sesión',
    );
    if (!ok || !context.mounted) return;
    // El campo de búsqueda se recrea vacío al volver a entrar.
    context.read<EquiposProvider>().buscar('');
    context.go('/login');
  }

  void _simularError(BuildContext context, bool valor) {
    context.read<DemoSettings>().simuladorError = valor;
    context.read<EquiposProvider>().cargar();
    context.read<CategoriasProvider>().cargar();
    context.read<MantenimientosProvider>().cargar();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ListaTemplate(
      title: 'Perfil',
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Column(
            spacing: Spacing.sm,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: cs.primaryContainer,
                child: Icon(Icons.person, size: 40, color: cs.onPrimaryContainer),
              ),
              Text('Alex García', style: theme.textTheme.titleLarge),
              Text(
                'alex@aitec.edu.ec',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
              const StatusBadge(label: 'ADMIN', tono: BadgeTono.primario),
            ],
          ),
          const SizedBox(height: Spacing.xl),
          Card.filled(
            margin: EdgeInsets.zero,
            color: cs.surfaceContainerLow,
            child: ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Galería de diseño'),
              subtitle: const Text('Todos los componentes de la app'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/galeria'),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Card.filled(
            margin: EdgeInsets.zero,
            color: cs.surfaceContainerLow,
            child: SwitchListTile(
              secondary: const Icon(Icons.cloud_off_outlined),
              title: const Text('Simular error de red'),
              subtitle: const Text('Recarga los datos y hace fallar la carga'),
              value: context.watch<DemoSettings>().simuladorError,
              onChanged: (v) => _simularError(context, v),
            ),
          ),
          const SizedBox(height: Spacing.xl),
          AppButton(
            label: 'Cerrar sesión',
            icon: Icons.logout,
            style: AppButtonStyle.outlined,
            onPressed: () => _cerrarSesion(context),
          ),
        ],
      ),
    );
  }
}
