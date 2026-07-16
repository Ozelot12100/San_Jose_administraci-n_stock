import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../../insumos/data/insumos_repo.dart';
import '../../insumos/domain/insumo.dart';
import '../../movimientos/data/movimientos_repo.dart';

/// Movimientos de las últimas 24 h (para la tarjeta del dashboard).
final _movimientosHoyProvider = FutureProvider<int>((ref) async {
  final desde = DateTime.now().toUtc().subtract(const Duration(hours: 24));
  final lista = await ref
      .watch(movimientosRepoProvider)
      .listar(FiltroMovimientos(desdeUtc: desde, limite: 500));
  return lista.length;
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insumos = ref.watch(insumosProvider);
    final bajoStock = ref.watch(insumosBajoStockProvider);
    final proveedores = ref.watch(proveedoresProvider);
    final movsHoy = ref.watch(_movimientosHoyProvider);

    Future<void> refrescar() async {
      ref
        ..invalidate(insumosProvider)
        ..invalidate(insumosBajoStockProvider)
        ..invalidate(proveedoresProvider)
        ..invalidate(_movimientosHoyProvider);
    }

    return RefreshIndicator(
      onRefresh: refrescar,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Tarjeta(
                titulo: 'Insumos activos',
                icono: Icons.inventory_2_outlined,
                valor: insumos.whenOrNull(data: (l) => '${l.length}'),
              ),
              _Tarjeta(
                titulo: 'Bajo stock',
                icono: Icons.warning_amber_outlined,
                valor: bajoStock.whenOrNull(data: (l) => '${l.length}'),
                alerta: (bajoStock.valueOrNull?.isNotEmpty ?? false),
              ),
              _Tarjeta(
                titulo: 'Movimientos (24 h)',
                icono: Icons.swap_vert,
                valor: movsHoy.whenOrNull(data: (n) => '$n'),
              ),
              _Tarjeta(
                titulo: 'Proveedores',
                icono: Icons.local_shipping_outlined,
                valor: proveedores.whenOrNull(data: (l) => '${l.length}'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Alertas de stock',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          AsyncValueView(
            valor: bajoStock,
            alReintentar: () => ref.invalidate(insumosBajoStockProvider),
            datos: (lista) => lista.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                        child: Text('Sin alertas: todo el stock está sano.')),
                  )
                : Column(
                    children: [for (final i in lista) _AlertaTile(insumo: i)],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.titulo,
    required this.icono,
    required this.valor,
    this.alerta = false,
  });

  final String titulo;
  final IconData icono;
  final String? valor;
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return SizedBox(
      width: 220,
      child: Card(
        color: alerta ? colores.errorContainer : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icono,
                  size: 34,
                  color: alerta ? colores.error : colores.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(valor ?? '—',
                        style: Theme.of(context).textTheme.headlineSmall),
                    Text(titulo,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertaTile extends StatelessWidget {
  const _AlertaTile({required this.insumo});
  final Insumo insumo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Icon(Icons.warning_amber, color: colores.error),
        title: Text(insumo.nombre),
        subtitle: Text(insumo.proveedorNombre ?? 'Sin proveedor'),
        trailing: Text(
          '${insumo.stock} / mín ${insumo.stockMinimo}',
          style: TextStyle(color: colores.error, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
