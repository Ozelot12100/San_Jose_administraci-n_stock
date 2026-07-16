import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../data/insumos_repo.dart';
import '../domain/insumo.dart';
import 'insumo_form_dialog.dart';

final _busquedaProvider = StateProvider<String>((_) => '');

class InsumosScreen extends ConsumerWidget {
  const InsumosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insumos = ref.watch(insumosProvider);
    final busqueda = ref.watch(_busquedaProvider).toLowerCase();
    final esAdmin = ref.watch(perfilActualProvider)?.esAdmin ?? false;

    return Scaffold(
      floatingActionButton: esAdmin
          ? FloatingActionButton.extended(
              onPressed: () => mostrarInsumoForm(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo insumo'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar insumo',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) =>
                  ref.read(_busquedaProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: AsyncValueView(
              valor: insumos,
              alReintentar: () => ref.invalidate(insumosProvider),
              datos: (lista) {
                final filtrados = busqueda.isEmpty
                    ? lista
                    : lista
                        .where(
                            (i) => i.nombre.toLowerCase().contains(busqueda))
                        .toList();
                if (filtrados.isEmpty) {
                  return const Center(child: Text('Sin insumos.'));
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(insumosProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: filtrados.length,
                    itemBuilder: (_, i) =>
                        _InsumoTile(insumo: filtrados[i], esAdmin: esAdmin),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InsumoTile extends ConsumerWidget {
  const _InsumoTile({required this.insumo, required this.esAdmin});
  final Insumo insumo;
  final bool esAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        title: Text(insumo.nombre),
        subtitle: Text([
          if (insumo.descripcion != null) insumo.descripcion!,
          insumo.proveedorNombre ?? 'Sin proveedor',
        ].join(' · ')),
        leading: CircleAvatar(
          backgroundColor:
              insumo.bajoStock ? colores.errorContainer : colores.primaryContainer,
          child: Text(
            '${insumo.stock}',
            style: TextStyle(
              color: insumo.bajoStock ? colores.error : colores.primary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        trailing: esAdmin
            ? PopupMenuButton<String>(
                onSelected: (accion) async {
                  switch (accion) {
                    case 'editar':
                      await mostrarInsumoForm(context, ref, insumo: insumo);
                    case 'desactivar':
                      final confirmado = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Desactivar insumo'),
                              content: Text(
                                  'Se ocultará "${insumo.nombre}" de la operación '
                                  'diaria. Su historial se conserva.'),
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
                        await ref
                            .read(insumosRepoProvider)
                            .activar(insumo.id, false);
                        ref
                          ..invalidate(insumosProvider)
                          ..invalidate(insumosBajoStockProvider);
                      } catch (e) {
                        if (context.mounted) mostrarError(context, e);
                      }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'editar', child: Text('Editar')),
                  PopupMenuItem(value: 'desactivar', child: Text('Desactivar')),
                ],
              )
            : Text('mín ${insumo.stockMinimo}'),
      ),
    );
  }
}
