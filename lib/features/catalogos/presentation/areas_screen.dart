import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/validadores.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../data/catalogos_repo.dart';
import '../domain/area.dart';

class AreasScreen extends ConsumerWidget {
  const AreasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final areas = ref.watch(areasTodasProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editarNombre(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nueva área'),
      ),
      body: AsyncValueView(
        valor: areas,
        alReintentar: () => ref.invalidate(areasTodasProvider),
        datos: (lista) => ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            ContenidoPagina(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EncabezadoPagina(
                    titulo: 'Áreas',
                    subtitulo: 'Zonas de la clínica que consumen insumos. '
                        'Desactivar un área conserva su historial.',
                  ),
                  if (lista.isEmpty)
                    const _VacioCatalogo(mensaje: 'Aún no hay áreas.')
                  else
                    for (final a in lista)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TarjetaArea(
                          area: a,
                          onEditar: () => _editarNombre(context, ref, area: a),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarNombre(BuildContext context, WidgetRef ref,
      {Area? area}) async {
    final controller = TextEditingController(text: area?.nombre ?? '');
    final formKey = GlobalKey<FormState>();
    try {
      // Un Form de verdad: un nombre vacío ya no cierra el diálogo en
      // silencio (antes parecía que guardaba y no guardaba nada).
      final nombre = await showDialog<String>(
        context: context,
        builder: (ctx) {
          void guardar() {
            if (formKey.currentState!.validate()) {
              Navigator.pop(ctx, controller.text.trim());
            }
          }

          return AlertDialog(
            title: Text(area == null ? 'Nueva área' : 'Renombrar área'),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                    labelText: 'Nombre *', counterText: ''),
                maxLength: Limites.nombreMax,
                validator: validarNombre,
                onFieldSubmitted: (_) => guardar(),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar')),
              FilledButton(onPressed: guardar, child: const Text('Guardar')),
            ],
          );
        },
      );
      if (nombre == null || !context.mounted) return;
      try {
        final repo = ref.read(catalogosRepoProvider);
        if (area == null) {
          await repo.crearArea(nombre);
        } else {
          await repo.renombrarArea(area.id, nombre);
        }
        ref.invalidate(areasTodasProvider);
      } catch (e) {
        if (context.mounted) mostrarError(context, e);
      }
    } finally {
      controller.dispose();
    }
  }
}

class _TarjetaArea extends ConsumerWidget {
  const _TarjetaArea({required this.area, required this.onEditar});
  final Area area;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    return TarjetaApp(
      onTap: onEditar,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: area.activo
                  ? tema.colorScheme.primaryContainer
                  : tema.colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.apartment_outlined,
                size: 20,
                color: area.activo
                    ? tema.colorScheme.primary
                    : tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(area.nombre, style: tema.textTheme.titleSmall),
                Text(area.activo ? 'Activa' : 'Inactiva',
                    style: tema.textTheme.bodySmall),
              ],
            ),
          ),
          Switch(
            value: area.activo,
            onChanged: (v) async {
              try {
                await ref.read(catalogosRepoProvider).activarArea(area.id, v);
                ref.invalidate(areasTodasProvider);
              } catch (e) {
                if (context.mounted) mostrarError(context, e);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _VacioCatalogo extends StatelessWidget {
  const _VacioCatalogo({required this.mensaje});
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return TarjetaApp(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Center(
          child: Text(mensaje, style: Theme.of(context).textTheme.bodyMedium)),
    );
  }
}
