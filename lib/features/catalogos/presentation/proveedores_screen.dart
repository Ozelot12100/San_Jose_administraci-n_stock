import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/validadores.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../data/catalogos_repo.dart';
import '../domain/proveedor.dart';

class ProveedoresScreen extends ConsumerWidget {
  const ProveedoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proveedores = ref.watch(proveedoresTodosProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
      body: AsyncValueView(
        valor: proveedores,
        alReintentar: () => ref.invalidate(proveedoresTodosProvider),
        datos: (lista) => ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            ContenidoPagina(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EncabezadoPagina(
                    titulo: 'Proveedores',
                    subtitulo: 'Quién surte cada insumo. '
                        'Desactivar conserva el historial de compras.',
                  ),
                  if (lista.isEmpty)
                    TarjetaApp(
                      padding: const EdgeInsets.symmetric(
                          vertical: 40, horizontal: 16),
                      child: Center(
                        child: Text('Aún no hay proveedores.',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),
                    )
                  else
                    for (final p in lista)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TarjetaProveedor(
                          proveedor: p,
                          onEditar: () =>
                              _mostrarForm(context, ref, proveedor: p),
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

  void _mostrarForm(BuildContext context, WidgetRef ref,
      {Proveedor? proveedor}) {
    showDialog<void>(
      context: context,
      builder: (_) => _ProveedorFormDialog(proveedor: proveedor),
    );
  }
}

class _TarjetaProveedor extends ConsumerWidget {
  const _TarjetaProveedor({required this.proveedor, required this.onEditar});
  final Proveedor proveedor;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final detalles = [
      if (proveedor.telefono?.isNotEmpty ?? false) proveedor.telefono!,
      if (proveedor.direccion?.isNotEmpty ?? false) proveedor.direccion!,
    ].join(' · ');

    return TarjetaApp(
      onTap: onEditar,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: proveedor.activo
                  ? tema.colorScheme.primaryContainer
                  : tema.colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_shipping_outlined,
                size: 20,
                color: proveedor.activo
                    ? tema.colorScheme.primary
                    : tema.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(proveedor.nombre,
                    style: tema.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(detalles.isEmpty ? 'Sin datos de contacto' : detalles,
                    style: tema.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Switch(
            value: proveedor.activo,
            onChanged: (v) async {
              try {
                await ref
                    .read(catalogosRepoProvider)
                    .activarProveedor(proveedor.id, v);
                ref.invalidate(proveedoresTodosProvider);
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
      ref.invalidate(proveedoresTodosProvider);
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
                decoration: const InputDecoration(
                    labelText: 'Nombre *', counterText: ''),
                maxLength: Limites.nombreMax,
                validator: validarNombre,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _telefonoCtrl,
                decoration: const InputDecoration(
                    labelText: 'Teléfono', counterText: ''),
                keyboardType: TextInputType.phone,
                maxLength: Limites.telefonoMax,
                validator: validarTelefono,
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
