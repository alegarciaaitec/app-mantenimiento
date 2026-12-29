import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Las reglas son las de la API (`RegisterDto`). El rol no se elige: la API
/// crea siempre cuentas de TÉCNICO.
class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final entro = await auth.registrar(
      nombre: _nombre.text,
      email: _email.text,
      password: _password.text,
    );
    if (!entro && mounted) showAppSnackBar(context, auth.error!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ocupado = context.select<AuthProvider, bool>((a) => a.ocupado);
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(Spacing.xl),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Spacing.lg,
              children: [
                AppTextField(
                  label: 'Nombre',
                  controller: _nombre,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Ingresa tu nombre'
                      : null,
                ),
                AppTextField(
                  label: 'Correo electrónico',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Ingresa un correo válido'
                      : null,
                ),
                AppTextField(
                  label: 'Contraseña',
                  controller: _password,
                  obscure: true,
                  helper: 'Mínimo 8 caracteres',
                  validator: (v) => (v == null || v.length < 8)
                      ? 'Mínimo 8 caracteres'
                      : null,
                ),
                Text(
                  'Las cuentas nuevas son de técnico.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                AppButton(
                  label: ocupado ? 'Creando…' : 'Registrarme',
                  onPressed: ocupado ? null : _crear,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
