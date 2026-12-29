import 'package:app_mantenimiento/core/theme/theme.dart';
import 'package:app_mantenimiento/state/state.dart';
import 'package:material_ui/material_ui.dart';

class ListaPaginada<T> extends StatefulWidget {
  const ListaPaginada({super.key, required this.provider, required this.itemBuilder});

  final ListaPaginadaNotifier<T> provider;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<ListaPaginada<T>> createState() => _ListaPaginadaState<T>();
}

class _ListaPaginadaState<T> extends State<ListaPaginada<T>> {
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

  /// A 200 px del final de la lista, se pide la página siguiente.
  void _alDesplazar() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      widget.provider.cargarMas();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final lista = provider.items;
    final hayPie = provider.cargandoMas || provider.errorMas != null;

    // Si la primera página no llena la pantalla no hay scroll que dispare la
    // siguiente: se pide aquí.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scroll.hasClients &&
          _scroll.position.maxScrollExtent == 0 &&
          provider.hayMas) {
        provider.cargarMas();
      }
    });

    return RefreshIndicator(
      onRefresh: () => provider.cargar(silencioso: true),
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, 88),
        itemCount: lista.length + (hayPie ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
        itemBuilder: (context, i) => i == lista.length
            ? _PieDeLista(provider)
            : widget.itemBuilder(context, lista[i]),
      ),
    );
  }
}

class _PieDeLista extends StatelessWidget {
  const _PieDeLista(this.provider);

  final ListaPaginadaNotifier<Object?> provider;

  @override
  Widget build(BuildContext context) {
    if (provider.cargandoMas) {
      return const Padding(
        padding: EdgeInsets.all(Spacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        Text(
          provider.errorMas ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(
          onPressed: provider.cargarMas,
          child: const Text('Reintentar'),
        ),
      ],
    );
  }
}
