import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/validadores.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../../movimientos/data/movimientos_repo.dart';
import '../data/insumos_repo.dart';
import '../domain/insumo.dart';

Future<void> mostrarInsumoForm(BuildContext context, WidgetRef ref,
    {Insumo? insumo}) {
  return showDialog(
    context: context,
    builder: (_) => _InsumoFormDialog(insumo: insumo),
  );
}

class _InsumoFormDialog extends ConsumerStatefulWidget {
  const _InsumoFormDialog({this.insumo});
  final Insumo? insumo;

  @override
  ConsumerState<_InsumoFormDialog> createState() => _InsumoFormDialogState();
}

class _InsumoFormDialogState extends ConsumerState<_InsumoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  // Controllers creados una vez y liberados en dispose (el legacy los fugaba).
  late final _nombreCtrl =
      TextEditingController(text: widget.insumo?.nombre ?? '');
  late final _descCtrl =
      TextEditingController(text: widget.insumo?.descripcion ?? '');
  late final _unidadCtrl =
      TextEditingController(text: widget.insumo?.unidad ?? '');
  late final _minimoCtrl =
      TextEditingController(text: '${widget.insumo?.stockMinimo ?? 0}');
  late final _stockInicialCtrl = TextEditingController(text: '0');
  String? _idProveedor;
  String? _idAreaInicial;
  bool _enviando = false;

  int get _stockInicial => int.tryParse(_stockInicialCtrl.text) ?? 0;

  @override
  void initState() {
    super.initState();
    _idProveedor = widget.insumo?.idProveedor;
    // El área solo se pide si hay stock inicial que justificar, así que el
    // formulario tiene que reaccionar a lo que se escriba en la cantidad.
    _stockInicialCtrl.addListener(_alCambiarStockInicial);
  }

  void _alCambiarStockInicial() => setState(() {});

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    _unidadCtrl.dispose();
    _minimoCtrl.dispose();
    _stockInicialCtrl
      ..removeListener(_alCambiarStockInicial)
      ..dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(insumosRepoProvider).guardar(
            id: widget.insumo?.id,
            nombre: _nombreCtrl.text,
            descripcion: _descCtrl.text,
            unidad: _unidadCtrl.text,
            stockMinimo: int.parse(_minimoCtrl.text),
            idProveedor: _idProveedor,
            stockInicial: _stockInicial,
            idAreaStockInicial: _idAreaInicial,
          );
      ref
        ..invalidate(insumosProvider)
        ..invalidate(insumosBajoStockProvider)
        // El stock inicial entra como movimiento: el historial cambió.
        ..invalidate(movimientosProvider);
      if (mounted) {
        Navigator.pop(context);
        mostrarExito(context,
            widget.insumo == null ? 'Insumo creado.' : 'Insumo actualizado.');
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proveedores = ref.watch(proveedoresProvider);
    final areas = ref.watch(areasProvider);
    final esNuevo = widget.insumo == null;

    return AlertDialog(
      title: Text(esNuevo ? 'Nuevo insumo' : 'Editar insumo'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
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
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  maxLength: 500,
                ),
                TextFormField(
                  controller: _unidadCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Unidad (caja, pieza...)', counterText: ''),
                  maxLength: Limites.unidadMax,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minimoCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Stock mínimo *', counterText: ''),
                        keyboardType: TextInputType.number,
                        inputFormatters: [soloDigitos],
                        maxLength: 6,
                        validator: validarEnteroDeStock,
                      ),
                    ),
                    if (esNuevo) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _stockInicialCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Stock inicial', counterText: ''),
                          keyboardType: TextInputType.number,
                          inputFormatters: [soloDigitos],
                          maxLength: 6,
                          validator: validarEnteroDeStock,
                        ),
                      ),
                    ],
                  ],
                ),
                // El stock inicial se registra como una entrada, no se escribe
                // a mano en el saldo: por eso hay que decir dónde está.
                if (esNuevo && _stockInicial > 0) ...[
                  const SizedBox(height: 12),
                  areas.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => const Text('No se pudieron cargar las áreas'),
                    data: (lista) => DropdownButtonFormField<String>(
                      initialValue: _idAreaInicial,
                      decoration: const InputDecoration(
                        labelText: 'Área donde está ese stock *',
                        helperText: 'Se registrará como una entrada.',
                      ),
                      items: [
                        for (final a in lista)
                          DropdownMenuItem(value: a.id, child: Text(a.nombre)),
                      ],
                      onChanged: (v) => setState(() => _idAreaInicial = v),
                      validator: (v) => v == null ? 'Elige el área' : null,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                proveedores.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => const Text('No se pudo cargar proveedores'),
                  data: (lista) => DropdownButtonFormField<String?>(
                    initialValue: _idProveedor,
                    decoration: const InputDecoration(labelText: 'Proveedor'),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Sin proveedor')),
                      for (final p in lista)
                        DropdownMenuItem(value: p.id, child: Text(p.nombre)),
                    ],
                    onChanged: (v) => setState(() => _idProveedor = v),
                  ),
                ),
              ],
            ),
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
          child: Text(esNuevo ? 'Crear' : 'Guardar'),
        ),
      ],
    );
  }
}
