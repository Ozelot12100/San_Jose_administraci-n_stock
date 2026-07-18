import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/ui.dart';
import '../auth/presentation/sesion_controller.dart';

class _Destino {
  const _Destino(this.ruta, this.etiqueta, this.icono, {this.soloAdmin = false});
  final String ruta;
  final String etiqueta;
  final IconData icono;
  final bool soloAdmin;
}

const _destinos = [
  _Destino('/', 'Inicio', Icons.grid_view_outlined),
  _Destino('/insumos', 'Insumos', Icons.inventory_2_outlined),
  _Destino('/movimientos', 'Movimientos', Icons.swap_horiz),
  _Destino('/proveedores', 'Proveedores', Icons.local_shipping_outlined,
      soloAdmin: true),
  _Destino('/areas', 'Áreas', Icons.apartment_outlined, soloAdmin: true),
  _Destino('/usuarios', 'Usuarios', Icons.people_outline, soloAdmin: true),
  _Destino('/reportes', 'Reportes', Icons.bar_chart_outlined, soloAdmin: true),
];

/// En móvil la barra inferior solo admite unos pocos destinos; el resto (todo
/// lo administrativo) se agrupa detrás de "Más".
const _maxEnBarraInferior = 3;

class ShellScaffold extends ConsumerWidget {
  const ShellScaffold({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(perfilActualProvider);
    final visibles = _destinos
        .where((d) => !d.soloAdmin || (perfil?.esAdmin ?? false))
        .toList();
    final ubicacion = GoRouterState.of(context).matchedLocation;
    var indice = visibles.indexWhere((d) => d.ruta == ubicacion);
    if (indice < 0) indice = 0;

    return esEscritorio(context)
        ? _LayoutEscritorio(visibles: visibles, indice: indice, child: child)
        : _LayoutMovil(visibles: visibles, indice: indice, child: child);
  }
}

// ---------------------------------------------------------------------------
// Escritorio: barra lateral con marca, destinos y acciones de cuenta.
// ---------------------------------------------------------------------------
class _LayoutEscritorio extends ConsumerWidget {
  const _LayoutEscritorio({
    required this.visibles,
    required this.indice,
    required this.child,
  });

  final List<_Destino> visibles;
  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final perfil = ref.watch(perfilActualProvider);

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 260,
            decoration: BoxDecoration(
              color: tema.cardTheme.color,
              border: Border(
                  right: BorderSide(color: tema.colorScheme.outlineVariant)),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: MarcaSanJose(),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (var i = 0; i < visibles.length; i++)
                          _ItemLateral(
                            destino: visibles[i],
                            activo: i == indice,
                            onTap: () => context.go(visibles[i].ruta),
                          ),
                      ],
                    ),
                  ),
                  Divider(color: tema.colorScheme.outlineVariant),
                  if (perfil != null)
                    // El bloque de identidad lleva a Mi cuenta, como el área
                    // de usuario del sidebar de family-hub.
                    InkWell(
                      onTap: () => context.go('/cuenta'),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(perfil.nombreCompleto,
                                      style: tema.textTheme.titleSmall,
                                      overflow: TextOverflow.ellipsis),
                                  Text(
                                    perfil.esAdmin
                                        ? 'Administrador'
                                        : 'Empleado',
                                    style: tema.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.manage_accounts_outlined,
                                size: 20,
                                color: tema.colorScheme.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: _ItemLateral(
                      destino: const _Destino('', 'Cerrar sesión', Icons.logout),
                      activo: false,
                      onTap: () =>
                          ref.read(sesionProvider.notifier).cerrarSesion(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _ItemLateral extends StatelessWidget {
  const _ItemLateral({
    required this.destino,
    required this.activo,
    required this.onTap,
  });

  final _Destino destino;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: activo ? tema.colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radioControl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radioControl),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  destino.icono,
                  size: 22,
                  color: activo
                      ? tema.colorScheme.onPrimary
                      : tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    destino.etiqueta,
                    style: tema.textTheme.labelLarge?.copyWith(
                      color: activo
                          ? tema.colorScheme.onPrimary
                          : tema.colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Móvil: AppBar con marca + barra de navegación inferior (alcanzable con el
// pulgar en el almacén) y hoja "Más" para las secciones administrativas.
// ---------------------------------------------------------------------------
class _LayoutMovil extends ConsumerWidget {
  const _LayoutMovil({
    required this.visibles,
    required this.indice,
    required this.child,
  });

  final List<_Destino> visibles;
  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final principales = visibles.take(_maxEnBarraInferior).toList();
    final extras = visibles.skip(_maxEnBarraInferior).toList();
    final enExtras = indice >= _maxEnBarraInferior;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const MarcaSanJose(compacta: true),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Inventario San José',
                  style: tema.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          // Mi cuenta agrupa perfil, tema y cerrar sesión: un solo action
          // en vez de un logout suelto imposible de deshacer por error.
          IconButton(
            tooltip: 'Mi cuenta',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.go('/cuenta'),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border:
              Border(top: BorderSide(color: tema.colorScheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: enExtras ? principales.length : indice,
          onDestinationSelected: (i) {
            if (i < principales.length) {
              context.go(principales[i].ruta);
            } else {
              _mostrarMas(context, extras);
            }
          },
          destinations: [
            for (final d in principales)
              NavigationDestination(icon: Icon(d.icono), label: d.etiqueta),
            if (extras.isNotEmpty)
              NavigationDestination(
                icon: Icon(enExtras ? visibles[indice].icono : Icons.more_horiz),
                label: enExtras ? visibles[indice].etiqueta : 'Más',
              ),
          ],
        ),
      ),
    );
  }

  void _mostrarMas(BuildContext context, List<_Destino> extras) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final d in extras)
              ListTile(
                leading: Icon(d.icono),
                title: Text(d.etiqueta),
                onTap: () {
                  Navigator.pop(ctx);
                  context.go(d.ruta);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
