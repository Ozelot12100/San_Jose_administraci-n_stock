import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formato.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../data/movimientos_repo.dart';
import '../domain/movimiento.dart';
import 'movimiento_form_dialog.dart';

final _filtroProvider =
    StateProvider<FiltroMovimientos>((_) => const FiltroMovimientos());

class MovimientosScreen extends ConsumerWidget {
  const MovimientosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(_filtroProvider);
    final movimientos = ref.watch(movimientosProvider(filtro));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarMovimientoForm(context, ref,
            alRegistrar: () =>
                ref.invalidate(movimientosProvider(filtro))),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: Column(
        children: [
          _BarraFiltros(filtro: filtro),
          Expanded(
            child: AsyncValueView(
              valor: movimientos,
              alReintentar: () =>
                  ref.invalidate(movimientosProvider(filtro)),
              datos: (lista) => lista.isEmpty
                  ? const Center(child: Text('Sin movimientos.'))
                  : RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(movimientosProvider(filtro)),
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: lista.length,
                        itemBuilder: (_, i) =>
                            _MovimientoTile(mov: lista[i]),
                      ),
                    ),
            ),
          ),
        ],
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ActionChip(
            avatar: const Icon(Icons.date_range, size: 18),
            label: Text(rangoTexto),
            onPressed: () async {
              final ahora = DateTime.now();
              final rango = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: ahora,
                initialDateRange: filtro.desdeUtc == null
                    ? null
                    : DateTimeRange(
                        start: filtro.desdeUtc!.toLocal(),
                        end: filtro.hastaUtc!.toLocal()),
              );
              if (rango == null) return;
              final utc = rangoLocalAUtc(rango.start, rango.end);
              ref.read(_filtroProvider.notifier).state = FiltroMovimientos(
                desdeUtc: utc.desdeUtc,
                hastaUtc: utc.hastaUtc,
                tipo: filtro.tipo,
              );
            },
          ),
          for (final tipo in TipoMovimiento.values)
            FilterChip(
              label: Text(tipo.etiqueta),
              selected: filtro.tipo == tipo,
              onSelected: (sel) {
                ref.read(_filtroProvider.notifier).state = FiltroMovimientos(
                  desdeUtc: filtro.desdeUtc,
                  hastaUtc: filtro.hastaUtc,
                  tipo: sel ? tipo : null,
                );
              },
            ),
          if (filtro.desdeUtc != null || filtro.tipo != null)
            IconButton(
              tooltip: 'Limpiar filtros',
              icon: const Icon(Icons.filter_alt_off),
              onPressed: () => ref.read(_filtroProvider.notifier).state =
                  const FiltroMovimientos(),
            ),
        ],
      ),
    );
  }
}

class _MovimientoTile extends StatelessWidget {
  const _MovimientoTile({required this.mov});
  final Movimiento mov;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final (icono, color) = switch (mov.tipo) {
      TipoMovimiento.entrada => (Icons.arrow_downward, colores.primary),
      TipoMovimiento.salida => (Icons.arrow_upward, colores.error),
      TipoMovimiento.ajuste => (Icons.build_outlined, colores.tertiary),
    };
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icono, color: color),
        ),
        title: Text('${mov.tipo.etiqueta} · ${mov.insumoNombre ?? '—'}'),
        subtitle: Text([
          fechaHora(mov.fechaUtc),
          mov.areaNombre ?? '—',
          mov.usuarioNombre ?? '—',
          if (mov.observaciones?.isNotEmpty ?? false) mov.observaciones!,
        ].join(' · ')),
        trailing: Text(
          '${mov.tipo == TipoMovimiento.salida ? '-' : '+'}${mov.cantidad}',
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}
