import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../data/catalogos_repo.dart';
import '../domain/proveedor.dart';

class ProveedoresScreen extends ConsumerWidget {
  const ProveedoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proveedores = ref.watch(proveedoresTodosProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
      body: AsyncValueView(
        valor: proveedores,
        alReintentar: () => ref.invalidate(proveedoresTodosProvider),
        datos: (lista) => lista.isEmpty
            ? const Center(child: Text('Sin proveedores.'))
            : ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 88),
                itemCount: lista.length,
                itemBuilder: (_, i) {
                  final p = lista[i];
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.local_shipping_outlined,
                          color: p.activo
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).disabledColor),
                      title: Text(p.nombre),
                      subtitle: Text([
                        if (p.telefono != null) p.telefono!,
                        if (p.direccion != null) p.direccion!,
                        if (!p.activo) 'INACTIVO',
                      ].join(' · ')),
                      onTap: () => _mostrarForm(context, ref, proveedor: p),
                      trailing: Switch(
                        value: p.activo,
                        onChanged: (v) async {
                          try {
                            await ref
                                .read(catalogosRepoProvider)
                                .activarProveedor(p.id, v);
                            ref
                              ..invalidate(proveedoresTodosProvider)
                              ..invalidate(proveedoresProvider);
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

  void _mostrarForm(BuildContext context, WidgetRef ref,
      {Proveedor? proveedor}) {
    showDialog<void>(
      context: context,
      builder: (_) => _ProveedorFormDialog(proveedor: proveedor),
    );
  }
}

class _ProveedorFormDialog extends ConsumerStatefulWidget {
  const _ProveedorFormDialog({this.proveedor});
  final Proveedor? proveedor;

  @override
  ConsumerState<_ProveedorFormDialog> createState() =>
      _ProveedorFormDialogState();
}

class _ProveedorFormDialogState extends ConsumerState<_ProveedorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nombreCtrl =
      TextEditingController(text: widget.proveedor?.nombre ?? '');
  late final _telefonoCtrl =
      TextEditingController(text: widget.proveedor?.telefono ?? '');
  late final _direccionCtrl =
      TextEditingController(text: widget.proveedor?.direccion ?? '');
  bool _enviando = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _direccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(catalogosRepoProvider).guardarProveedor(
            id: widget.proveedor?.id,
            nombre: _nombreCtrl.text,
            telefono: _telefonoCtrl.text,
            direccion: _direccionCtrl.text,
          );
      ref
        ..invalidate(proveedoresTodosProvider)
        ..invalidate(proveedoresProvider);
      if (mounted) {
        Navigator.pop(context);
        mostrarExito(context, 'Proveedor guardado.');
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.proveedor == null ? 'Nuevo proveedor' : 'Editar proveedor'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre *'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _telefonoCtrl,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _direccionCtrl,
                decoration: const InputDecoration(labelText: 'Dirección'),
                maxLength: 300,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _enviando ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _enviando ? null : _guardar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
