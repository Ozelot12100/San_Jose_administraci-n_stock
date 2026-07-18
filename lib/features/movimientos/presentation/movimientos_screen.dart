import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/colores_semanticos.dart';
import '../../../core/formato.dart';
import '../../../core/theme.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../data/movimientos_repo.dart';
import '../domain/movimiento.dart';
import 'movimiento_form_dialog.dart';

class _FiltroNotifier extends Notifier<FiltroMovimientos> {
  @override
  FiltroMovimientos build() => const FiltroMovimientos();
  void fijar(FiltroMovimientos f) => state = f;
}

final _filtroProvider =
    NotifierProvider<_FiltroNotifier, FiltroMovimientos>(_FiltroNotifier.new);

/// Color e icono de cada tipo de movimiento, en un solo lugar.
({Color color, Color fondo, IconData icono}) estiloDe(
    BuildContext context, TipoMovimiento tipo) {
  final s = context.semanticos;
  return switch (tipo) {
    TipoMovimiento.entrada =>
      (color: s.entrada, fondo: s.entradaContenedor, icono: Icons.arrow_downward),
    TipoMovimiento.salida =>
      (color: s.salida, fondo: s.salidaContenedor, icono: Icons.arrow_upward),
    TipoMovimiento.ajuste =>
      (color: s.ajuste, fondo: s.ajusteContenedor, icono: Icons.build_outlined),
  };
}

class MovimientosScreen extends ConsumerWidget {
  const MovimientosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(_filtroProvider);
    final movimientos = ref.watch(movimientosProvider(filtro));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarMovimientoForm(context, ref,
            alRegistrar: () => ref.invalidate(movimientosProvider(filtro))),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: AsyncValueView(
        valor: movimientos,
        alReintentar: () => ref.invalidate(movimientosProvider(filtro)),
        datos: (lista) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(movimientosProvider(filtro)),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              ContenidoPagina(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EncabezadoPagina(
                      titulo: 'Historial de Movimientos',
                      subtitulo:
                          'Registro de entradas, salidas y ajustes de inventario.',
                    ),
                    _BarraFiltros(filtro: filtro),
                    const SizedBox(height: 16),
                    if (lista.isEmpty)
                      TarjetaApp(
                        padding: const EdgeInsets.symmetric(
                            vertical: 40, horizontal: 16),
                        child: Column(
                          children: [
                            Icon(Icons.swap_horiz,
                                size: 40,
                                color: Theme.of(context).colorScheme.outline),
                            const SizedBox(height: 12),
                            Text('Sin movimientos con estos filtros.',
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      )
                    else
                      for (final m in lista)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _TarjetaMovimiento(mov: m),
                        ),
                    if (lista.length >= filtro.limite)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Center(
                          child: Text(
                            'Mostrando los ${filtro.limite} más recientes. '
                            'Acota el rango de fechas para ver otros.',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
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

class _BarraFiltros extends ConsumerWidget {
  const _BarraFiltros({required this.filtro});
  final FiltroMovimientos filtro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rangoTexto = (filtro.desdeUtc == null)
        ? 'Todas las fechas'
        : '${fechaCorta(filtro.desdeUtc!)} — ${fechaCorta(filtro.hastaUtc!)}';

    final tema = Theme.of(context);

    // Una sola fila con scroll horizontal (el patrón de filtros de móvil):
    // el Wrap anterior partía los chips en dos renglones desiguales. Los
    // chips van NEUTROS en reposo y solo el filtro activo se enciende con
    // su color semántico — antes los tres estaban pintados siempre y
    // parecían alertas permanentes.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          ActionChip(
            avatar: Icon(Icons.calendar_today_outlined,
                size: 16, color: tema.colorScheme.onSurfaceVariant),
            label: Text(rangoTexto),
            labelStyle: tema.textTheme.labelLarge
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            side: BorderSide(color: tema.colorScheme.outlineVariant),
            backgroundColor: Colors.transparent,
            onPressed: () async {
              final rango = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDateRange: filtro.desdeUtc == null
                    ? null
                    : DateTimeRange(
                        start: filtro.desdeUtc!.toLocal(),
                        end: filtro.hastaUtc!.toLocal()),
              );
              if (rango == null) return;
              final utc = rangoLocalAUtc(rango.start, rango.end);
              ref.read(_filtroProvider.notifier).fijar(FiltroMovimientos(
                desdeUtc: utc.desdeUtc,
                hastaUtc: utc.hastaUtc,
                tipo: filtro.tipo,
              ));
            },
          ),
          for (final tipo in TipoMovimiento.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Builder(builder: (context) {
                final e = estiloDe(context, tipo);
                final sel = filtro.tipo == tipo;
                return FilterChip(
                  label: Text(tipo.etiqueta),
                  selected: sel,
                  showCheckmark: false,
                  avatar: Icon(e.icono,
                      size: 15,
                      color:
                          sel ? e.color : tema.colorScheme.onSurfaceVariant),
                  backgroundColor: Colors.transparent,
                  selectedColor: e.fondo,
                  side: BorderSide(
                      color: sel ? e.color : tema.colorScheme.outlineVariant,
                      width: sel ? 1.5 : 1),
                  labelStyle: tema.textTheme.labelLarge?.copyWith(
                    color:
                        sel ? e.color : tema.colorScheme.onSurfaceVariant,
                    fontWeight: sel ? FontWeight.w600 : null,
                  ),
                  onSelected: (v) {
                    ref.read(_filtroProvider.notifier).fijar(FiltroMovimientos(
                      desdeUtc: filtro.desdeUtc,
                      hastaUtc: filtro.hastaUtc,
                      tipo: v ? tipo : null,
                    ));
                  },
                );
              }),
            ),
          if (filtro.desdeUtc != null || filtro.tipo != null)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: IconButton(
                tooltip: 'Limpiar filtros',
                icon: const Icon(Icons.filter_alt_off_outlined, size: 20),
                onPressed: () => ref
                    .read(_filtroProvider.notifier)
                    .fijar(const FiltroMovimientos()),
              ),
            ),
        ],
      ),
    );
  }
}

class _TarjetaMovimiento extends StatelessWidget {
  const _TarjetaMovimiento({required this.mov});
  final Movimiento mov;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final e = estiloDe(context, mov.tipo);
    final signo = switch (mov.tipo) {
      TipoMovimiento.entrada => '+',
      TipoMovimiento.salida => '-',
      TipoMovimiento.ajuste => '±',
    };

    return TarjetaApp(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: e.fondo, shape: BoxShape.circle),
            child: Icon(e.icono, color: e.color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${mov.tipo.etiqueta} · ${mov.insumoNombre ?? '—'}',
                        style: tema.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(fechaHora(mov.fechaUtc),
                        style: AppTheme.tabular(tema.textTheme.bodySmall!)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    mov.areaNombre ?? '—',
                    mov.usuarioNombre ?? '—',
                    if (mov.observaciones?.isNotEmpty ?? false)
                      mov.observaciones!,
                  ].join(' • '),
                  style: tema.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$signo${mov.cantidad}',
            style: AppTheme.tabular(
              tema.textTheme.titleLarge!.copyWith(color: e.color),
            ),
          ),
        ],
      ),
    );
  }
}
