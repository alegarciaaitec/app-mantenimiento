import 'package:app_mantenimiento/core/errors/errors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/data/models/models.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:app_mantenimiento/ui/atoms/atoms.dart';
import 'package:app_mantenimiento/ui/molecules/molecules.dart';
import 'package:app_mantenimiento/ui/organisms/organisms.dart';

/// Crear (id == null) o editar un equipo. En el prototipo solo valida
/// y muestra el mensaje; guardar de verdad llega con la API (clase 5).
class EquipoFormPage extends StatefulWidget {
  const EquipoFormPage({super.key, this.id});

  final int? id;

  @override
  State<EquipoFormPage> createState() => _EquipoFormPageState();
}

class _EquipoFormPageState extends State<EquipoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  final _nombre = TextEditingController();
  final _marca = TextEditingController();
  final _ubicacion = TextEditingController();
  int? _categoriaId;
  bool _cargando = false; // pidiendo el equipo a editar
  String? _errorCarga;
  bool _noExiste = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _cargarEquipo();
  }

  @override
  void dispose() {
    _codigo.dispose();
    _nombre.dispose();
    _marca.dispose();
    _ubicacion.dispose();
    super.dispose();
  }

  Future<void> _cargarEquipo() async {
    setState(() {
      _cargando = true;
      _errorCarga = null;
    });
    try {
      final e = await context.read<EquiposProvider>().obtenerPorId(widget.id!);
      if (!mounted) return;
      setState(() {
        _codigo.text = e.codigo;
        _nombre.text = e.nombre;
        _marca.text = e.marca ?? '';
        _ubicacion.text = e.ubicacion ?? '';
        _categoriaId = e.categoria.id;
        _cargando = false;
      });
    } on AppException catch (ex) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _noExiste = ex.statusCode == 404;
        _errorCarga = ex.message;
      });
    }
  }

  String? Function(String?) _requerido(int max) => (v) {
    if (v == null || v.trim().isEmpty) return 'Este campo es obligatorio';
    if (v.trim().length > max) return 'Máximo $max caracteres';
    return null;
  };

  String? Function(String?) _opcional(int max) =>
      (v) => (v != null && v.trim().length > max)
      ? 'Máximo $max caracteres'
      : null;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    final equipos = context.read<EquiposProvider>();
    try {
      if (widget.id == null) {
        await equipos.crear(
          codigo: _codigo.text,
          nombre: _nombre.text,
          marca: _marca.text,
          ubicacion: _ubicacion.text,
          categoriaId: _categoriaId!,
        );
      } else {
        await equipos.actualizar(
          widget.id!,
          codigo: _codigo.text,
          nombre: _nombre.text,
          marca: _marca.text,
          ubicacion: _ubicacion.text,
          categoriaId: _categoriaId!,
        );
      }
      if (!mounted) return;
      showAppSnackBar(context, 'Equipo guardado');
      context.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      // Por ejemplo un 409: ya existe un equipo con ese código. La persona
      // sigue en el formulario, con lo que escribió, y puede corregirlo.
      setState(() => _guardando = false);
      showAppSnackBar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.id != null;
    final titulo = editando ? 'Editar equipo' : 'Nuevo equipo';

    if (_cargando) {
      return Scaffold(
        appBar: AppBar(title: Text(titulo)),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_noExiste) {
      return Scaffold(
        appBar: AppBar(title: Text(titulo)),
        body: EstadoView(
          icon: Icons.search_off,
          title: 'Equipo no encontrado',
          message: 'Puede que haya sido eliminado.',
        ),
      );
    }
    if (_errorCarga != null) {
      return Scaffold(
        appBar: AppBar(title: Text(titulo)),
        body: EstadoView.error(message: _errorCarga!, onAction: _cargarEquipo,)
      );
    }

    final categorias = context.watch<CategoriasProvider>().items;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar equipo' : 'Nuevo equipo')),
      body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          Column(
            spacing: Spacing.lg,
            children: [
              AppTextField(
                label: 'Código',
                controller: _codigo,
                validator: _requerido(30),
                textInputAction: TextInputAction.next,
              ),
              AppTextField(
                label: 'Nombre del equipo',
                controller: _nombre,
                validator: _requerido(120),
                textInputAction: TextInputAction.next,
              ),
              AppTextField(label: 'Marca', controller: _marca, validator: _opcional(80),),
              AppTextField(label: 'Ubicación', controller: _ubicacion, validator: _opcional(120),),
              DropdownButtonFormField<int>(
                initialValue: categorias.any((c) => c.id == _categoriaId) ? _categoriaId : null,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: [
                  for (final c in categorias)
                    DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                ],
                validator: (v) => v == null ? 'Selecciona una categoría' : null,
                onChanged: (v) => setState(() => _categoriaId = v),
              ),
              const SizedBox(height: Spacing.sm),
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: _guardando ? 'Guardando..' : 'Guardar', 
                  onPressed: _guardando ? null : _guardar,
                ),
              ),
            ],
          ),
        ],
      ),
    )
    );
  }
}
