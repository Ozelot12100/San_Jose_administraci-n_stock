import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../data/catalogos_repo.dart';
import '../domain/area.dart';

class AreasScreen extends ConsumerWidget {
  const AreasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(areasTodasProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editarNombre(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nueva área'),
      ),
      body: AsyncValueView(
        valor: areas,
        alReintentar: () => ref.invalidate(areasTodasProvider),
        datos: (lista) => lista.isEmpty
            ? const Center(child: Text('Sin áreas.'))
            : ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 88),
                itemCount: lista.length,
                itemBuilder: (_, i) {
                  final a = lista[i];
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.apartment_outlined,
                          color: a.activo
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).disabledColor),
                      title: Text(a.nombre),
                      subtitle: a.activo ? null : const Text('INACTIVA'),
                      onTap: () => _editarNombre(context, ref, area: a),
                      trailing: Switch(
                        value: a.activo,
                        onChanged: (v) async {
                          try {
                            await ref
                                .read(catalogosRepoProvider)
                                .activarArea(a.id, v);
                            ref
                              ..invalidate(areasTodasProvider)
                              ..invalidate(areasProvider);
                          } catch (e) {
                            if (context.mounted) mostrarError(context, e);
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _editarNombre(BuildContext context, WidgetRef ref,
      {Area? area}) async {
    final controller = TextEditingController(text: area?.nombre ?? '');
    try {
      final nombre = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(area == null ? 'Nueva área' : 'Renombrar área'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Guardar'),
            ),
          ],
        ),
      );
      if (nombre == null || nombre.trim().isEmpty || !context.mounted) return;
      try {
        final repo = ref.read(catalogosRepoProvider);
        if (area == null) {
          await repo.crearArea(nombre);
        } else {
          await repo.renombrarArea(area.id, nombre);
        }
        ref
          ..invalidate(areasTodasProvider)
          ..invalidate(areasProvider);
      } catch (e) {
        if (context.mounted) mostrarError(context, e);
      }
    } finally {
      controller.dispose();
    }
  }
}
