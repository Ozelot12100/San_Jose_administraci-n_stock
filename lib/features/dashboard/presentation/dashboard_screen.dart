import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/colores_semanticos.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../../insumos/data/insumos_repo.dart';
import '../../insumos/domain/insumo.dart';
import '../../movimientos/data/movimientos_repo.dart';

/// Movimientos de las últimas 24 h (tarjeta del panel).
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
    final tema = Theme.of(context);
    final insumos = ref.watch(insumosProvider);
    final bajoStock = ref.watch(insumosBajoStockProvider);
    final proveedores = ref.watch(proveedoresProvider);
    final movsHoy = ref.watch(_movimientosHoyProvider);
    final hayAlertas = bajoStock.valueOrNull?.isNotEmpty ?? false;

    Future<void> refrescar() async {
      ref
        ..invalidate(insumosProvider)
        ..invalidate(insumosBajoStockProvider)
        ..invalidate(proveedoresTodosProvider)
        ..invalidate(_movimientosHoyProvider);
    }

    return RefreshIndicator(
      onRefresh: refrescar,
      child: ListView(
        children: [
          ContenidoPagina(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EncabezadoPagina(
                  titulo: 'Panel de Control',
                  subtitulo: 'Resumen operativo del inventario.',
                  acciones: [
                    IconButton.outlined(
                      tooltip: 'Actualizar',
                      onPressed: refrescar,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, restricciones) {
                    // 4 en fila en escritorio, 2x2 en móvil.
                    final columnas = restricciones.maxWidth >= 720 ? 4 : 2;
                    final ancho =
                        (restricciones.maxWidth - (columnas - 1) * 12) / columnas;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _Kpi(
                          ancho: ancho,
                          titulo: 'INSUMOS ACTIVOS',
                          icono: Icons.inventory_2_outlined,
                          valor: insumos.whenOrNull(data: (l) => '${l.length}'),
                        ),
                        _Kpi(
                          ancho: ancho,
                          titulo: 'BAJO STOCK',
                          icono: Icons.warning_amber_outlined,
                          valor: bajoStock.whenOrNull(data: (l) => '${l.length}'),
                          alerta: hayAlertas,
                        ),
                        _Kpi(
                          ancho: ancho,
                          titulo: 'MOVIMIENTOS (24 H)',
                          icono: Icons.swap_horiz,
                          valor: movsHoy.whenOrNull(data: (n) => '$n'),
                        ),
                        _Kpi(
                          ancho: ancho,
                          titulo: 'PROVEEDORES',
                          icono: Icons.local_shipping_outlined,
                          valor:
                              proveedores.whenOrNull(data: (l) => '${l.length}'),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Icon(Icons.notifications_active_outlined,
                        size: 20, color: context.semanticos.alerta),
                    const SizedBox(width: 8),
                    Text('Alertas de stock', style: tema.textTheme.titleMedium),
                    const Spacer(),
                    if (hayAlertas)
                      TextButton(
                        onPressed: () => context.go('/insumos'),
                        child: const Text('Ver insumos'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(color: tema.colorScheme.outlineVariant),
                const SizedBox(height: 12),
                AsyncValueView(
                  valor: bajoStock,
                  alReintentar: () => ref.invalidate(insumosBajoStockProvider),
                  datos: (lista) => lista.isEmpty
                      ? _SinAlertas()
                      : LayoutBuilder(
                          builder: (context, restricciones) {
                            final columnas =
                                restricciones.maxWidth >= 900 ? 3 : 1;
                            final ancho = (restricciones.maxWidth -
                                    (columnas - 1) * 12) /
                                columnas;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                for (final i in lista)
                                  SizedBox(
                                      width: ancho, child: _TarjetaAlerta(insumo: i)),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.ancho,
    required this.titulo,
    required this.icono,
    required this.valor,
    this.alerta = false,
  });

  final double ancho;
  final String titulo;
  final IconData icono;
  final String? valor;
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sem = context.semanticos;
    final color = alerta ? sem.alerta : tema.colorScheme.onSurface;

    return SizedBox(
      width: ancho,
      child: TarjetaApp(
        padding: EdgeInsets.zero,
        borde: alerta ? sem.alerta.withValues(alpha: 0.5) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          titulo,
                          style: tema.textTheme.labelMedium?.copyWith(
                            color: alerta ? sem.alerta : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(icono,
                          size: 20,
                          color: alerta
                              ? sem.alerta
                              : tema.colorScheme.onSurfaceVariant),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    valor ?? '—',
                    style: AppTheme.tabular(
                      tema.textTheme.displaySmall!.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
            // Acento inferior: marca visualmente la tarjeta que exige acción.
            if (alerta) Container(height: 4, color: sem.alerta),
          ],
        ),
      ),
    );
  }
}

class _SinAlertas extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return TarjetaApp(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.check_circle_outline,
              size: 36, color: context.semanticos.entrada),
          const SizedBox(height: 8),
          Text('Sin alertas: todo el stock está sano.',
              style: tema.textTheme.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _TarjetaAlerta extends StatelessWidget {
  const _TarjetaAlerta({required this.insumo});
  final Insumo insumo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sem = context.semanticos;
    // Crítico: stock a la mitad o menos del mínimo (incluye stock 0).
    final critico = insumo.stock * 2 <= insumo.stockMinimo;
    final color = critico ? tema.colorScheme.error : sem.alerta;
    final progreso = insumo.stockMinimo == 0
        ? 1.0
        : (insumo.stock / insumo.stockMinimo).clamp(0.0, 1.0);

    return TarjetaApp(
      acentoIzquierdo: color,
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(critico ? Icons.error_outline : Icons.warning_amber_outlined,
                  size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(insumo.nombre,
                        style: tema.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text('Prov: ${insumo.proveedorNombre ?? 'sin proveedor'}',
                        style: tema.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stock actual', style: tema.textTheme.labelSmall),
                  Text(
                    '${insumo.stock}',
                    style: AppTheme.tabular(
                      tema.textTheme.headlineSmall!.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Mínimo', style: tema.textTheme.labelSmall),
                  Text('${insumo.stockMinimo}',
                      style: AppTheme.tabular(tema.textTheme.titleMedium!)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 6,
              color: color,
              backgroundColor: tema.colorScheme.surfaceContainerHigh,
            ),
          ),
        ],
      ),
    );
  }
}
