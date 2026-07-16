import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/presentation/sesion_controller.dart';

class _Destino {
  const _Destino(this.ruta, this.etiqueta, this.icono, {this.soloAdmin = false});
  final String ruta;
  final String etiqueta;
  final IconData icono;
  final bool soloAdmin;
}

const _destinos = [
  _Destino('/', 'Inicio', Icons.dashboard_outlined),
  _Destino('/insumos', 'Insumos', Icons.inventory_2_outlined),
  _Destino('/movimientos', 'Movimientos', Icons.swap_vert),
  _Destino('/proveedores', 'Proveedores', Icons.local_shipping_outlined,
      soloAdmin: true),
  _Destino('/areas', 'Áreas', Icons.apartment_outlined, soloAdmin: true),
  _Destino('/usuarios', 'Usuarios', Icons.group_outlined, soloAdmin: true),
  _Destino('/reportes', 'Reportes', Icons.description_outlined,
      soloAdmin: true),
];

/// Layout responsive: NavigationRail en pantallas anchas (PC),
/// Drawer + AppBar en móviles. PWA-friendly.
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
    final esAncha = MediaQuery.sizeOf(context).width >= 800;

    final appBar = AppBar(
      title: Text(visibles[indice].etiqueta),
      actions: [
        if (perfil != null)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(
                perfil.nombreCompleto,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
        IconButton(
          tooltip: 'Cerrar sesión',
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(sesionProvider.notifier).cerrarSesion(),
        ),
      ],
    );

    if (esAncha) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: indice,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => context.go(visibles[i].ruta),
              destinations: [
                for (final d in visibles)
                  NavigationRailDestination(
                    icon: Icon(d.icono),
                    label: Text(d.etiqueta),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      drawer: NavigationDrawer(
        selectedIndex: indice,
        onDestinationSelected: (i) {
          Navigator.pop(context);
          context.go(visibles[i].ruta);
        },
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(28, 16, 16, 10),
            child: Text('Inventario San José'),
          ),
          for (final d in visibles)
            NavigationDrawerDestination(
              icon: Icon(d.icono),
              label: Text(d.etiqueta),
            ),
        ],
      ),
      body: child,
    );
  }
}
