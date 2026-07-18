import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/colores_semanticos.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../data/insumos_repo.dart';
import '../domain/insumo.dart';
import 'ajustar_stock_dialog.dart';
import 'insumo_form_dialog.dart';

class _BusquedaNotifier extends Notifier<String> {
  @override
  String build() => '';
  void fijar(String v) => state = v;
}

final _busquedaProvider =
    NotifierProvider.autoDispose<_BusquedaNotifier, String>(
        _BusquedaNotifier.new);

class InsumosScreen extends ConsumerWidget {
  const InsumosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insumos = ref.watch(insumosProvider);
    final busqueda = ref.watch(_busquedaProvider).trim().toLowerCase();
    final esAdmin = ref.watch(perfilActualProvider)?.esAdmin ?? false;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: esAdmin
          ? FloatingActionButton.extended(
              onPressed: () => mostrarInsumoForm(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo insumo'),
            )
          : null,
      body: AsyncValueView(
        valor: insumos,
        alReintentar: () => ref.invalidate(insumosProvider),
        datos: (lista) {
          final filtrados = busqueda.isEmpty
              ? lista
              : lista
                  .where((i) =>
                      i.nombre.toLowerCase().contains(busqueda) ||
                      (i.proveedorNombre ?? '').toLowerCase().contains(busqueda))
                  .toList();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(insumosProvider),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                ContenidoPagina(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EncabezadoPagina(
                        titulo: 'Lista de Insumos',
                        subtitulo: filtrados.length == lista.length
                            ? '${lista.length} ${lista.length == 1 ? 'registro' : 'registros'} en inventario.'
                            : '${filtrados.length} de ${lista.length} registros.',
                      ),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Buscar insumo o proveedor...',
                          prefixIcon: Icon(Icons.search, size: 20),
                        ),
                        onChanged: (v) =>
                            ref.read(_busquedaProvider.notifier).fijar(v),
                      ),
                      const SizedBox(height: 16),
                      if (filtrados.isEmpty)
                        _Vacio(hayBusqueda: busqueda.isNotEmpty)
                      else
                        for (final i in filtrados)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _TarjetaInsumo(insumo: i, esAdmin: esAdmin),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.hayBusqueda});
  final bool hayBusqueda;

  @override
  Widget build(BuildContext context) {
    return TarjetaApp(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined,
              size: 40, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            hayBusqueda
                ? 'Ningún insumo coincide con la búsqueda.'
                : 'Aún no hay insumos registrados.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TarjetaInsumo extends ConsumerWidget {
  const _TarjetaInsumo({required this.insumo, required this.esAdmin});
  final Insumo insumo;
  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final sem = context.semanticos;
    final bajo = insumo.bajoStock;

    return TarjetaApp(
      onTap: esAdmin ? () => mostrarInsumoForm(context, ref, insumo: insumo) : null,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          // Avatar con distintivo de estado: color + icono (no solo color).
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tema.colorScheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.medication_outlined,
                    color: tema.colorScheme.onSurfaceVariant, size: 22),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: tema.cardTheme.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    bajo ? Icons.error : Icons.check_circle,
                    size: 15,
                    color: bajo ? sem.alerta : sem.entrada,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insumo.nombre,
                    style: tema.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  [
                    'Prov: ${insumo.proveedorNombre ?? 'sin proveedor'}',
                    if (insumo.descripcion?.isNotEmpty ?? false)
                      insumo.descripcion!,
                  ].join(' · '),
                  style: tema.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ChipEstado(
            texto: '${insumo.stock}${insumo.unidad != null ? ' ${insumo.unidad}' : ''}',
            color: bajo ? sem.alerta : sem.entrada,
            fondo: bajo ? sem.alertaContenedor : sem.entradaContenedor,
          ),
          if (esAdmin)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: (accion) async {
                switch (accion) {
                  case 'editar':
                    await mostrarInsumoForm(context, ref, insumo: insumo);
                  case 'ajustar':
                    await mostrarAjustarStock(context, ref, insumo: insumo);
                  case 'desactivar':
                    await _confirmarDesactivar(context, ref);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(value: 'ajustar', child: Text('Ajustar stock')),
                PopupMenuItem(value: 'desactivar', child: Text('Desactivar')),
              ],
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text('mín ${insumo.stockMinimo}',
                  style: tema.textTheme.labelSmall),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmarDesactivar(BuildContext context, WidgetRef ref) async {
    final confirmado = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Desactivar insumo'),
            content: Text('Se ocultará "${insumo.nombre}" de la operación '
                'diaria. Su historial de movimientos se conserva.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancelar')),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Desactivar')),
            ],
          ),
        ) ??
        false;
    if (!confirmado || !context.mounted) return;
    try {
      await ref.read(insumosRepoProvider).activar(insumo.id, false);
      ref
        ..invalidate(insumosProvider)
        ..invalidate(insumosBajoStockProvider);
    } catch (e) {
      if (context.mounted) mostrarError(context, e);
    }
  }
}
