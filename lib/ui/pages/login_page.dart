import 'package:app_mantenimiento/core/network/network.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _avisar());
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _avisar() {
    if (!mounted) return;
    final error = context.read<AuthProvider>().error;
    if (error != null) showAppSnackBar(context, error);
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    final entro = await context
    .read<AuthProvider>()
    .iniciarSesion(_email.text, _password.text);
    if (!entro) _avisar();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ocupado = context.select<AuthProvider, bool>((a) => a.ocupado);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.lg,
                  children: [
                    Icon(Icons.build_circle, size: 72, color: cs.primary),
                    Text(
                      'Mantenimiento',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                    ),
                    Text(
                      'Inicia sesión para continuar',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Spacing.sm),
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
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Mínimo 6 caracteres'
                          : null,
                    ),
                    const SizedBox(height: Spacing.sm),
                    AppButton(
                      label: ocupado ? 'Esperando...' : 'Iniciar sesión', 
                      onPressed: ocupado ? null : _entrar,
                    ),
                    AppButton(
                      label: 'Crear cuenta',
                      style: AppButtonStyle.text, 
                      onPressed: ocupado ? null : () => context.push('/registro'),
                    ),
                    if (!ApiConfig.usarApi)
                      Text(
                        'Modo demo: admin@aitec.edu.ec o '
                        'tecnico@aitec.edu.ec, clave 123456',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
