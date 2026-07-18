import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/validadores.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../../insumos/data/insumos_repo.dart';
import '../../insumos/domain/insumo.dart';
import '../data/movimientos_repo.dart';
import '../domain/movimiento.dart';

Future<void> mostrarMovimientoForm(BuildContext context, WidgetRef ref,
    {required VoidCallback alRegistrar}) {
  return showDialog(
    context: context,
    builder: (_) => _MovimientoFormDialog(alRegistrar: alRegistrar),
  );
}

class _MovimientoFormDialog extends ConsumerStatefulWidget {
  const _MovimientoFormDialog({required this.alRegistrar});
  final VoidCallback alRegistrar;

  @override
  ConsumerState<_MovimientoFormDialog> createState() =>
      _MovimientoFormDialogState();
}

class _MovimientoFormDialogState extends ConsumerState<_MovimientoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _cantidadCtrl = TextEditingController(text: '1');
  late final _obsCtrl = TextEditingController();
  TipoMovimiento _tipo = TipoMovimiento.salida;
  String? _idInsumo;
  String? _idArea;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    // El empleado queda anclado a su área; el admin elige.
    _idArea = ref.read(perfilActualProvider)?.idArea;
  }

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  /// El insumo elegido, con su stock actual (de la misma caché que llenó el
  /// dropdown): sirve para la confirmación de salida grande y el aviso de
  /// bajo mínimo sin otro viaje a la red.
  Insumo? get _insumoElegido {
    final lista = ref.read(insumosProvider).value;
    if (lista == null || _idInsumo == null) return null;
    for (final i in lista) {
      if (i.id == _idInsumo) return i;
    }
    return null;
  }

  /// Una salida de más de la mitad del stock suele ser un typo: se confirma
  /// mostrando las cifras. Foco inicial en Cancelar (la opción segura).
  Future<bool> _confirmarSalidaGrande(Insumo insumo, int cantidad) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Confirmar salida grande?'),
        content: Text('Vas a sacar $cantidad de las ${insumo.stock} '
            '${insumo.unidad ?? 'unidades'} que hay de "${insumo.nombre}".'),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, registrar'),
          ),
        ],
      ),
    );
    return confirmado ?? false;
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    final cantidad = int.parse(_cantidadCtrl.text);
    final insumo = _insumoElegido;

    if (_tipo == TipoMovimiento.salida &&
        insumo != null &&
        esSalidaGrande(stock: insumo.stock, cantidad: cantidad)) {
      if (!await _confirmarSalidaGrande(insumo, cantidad)) return;
      if (!mounted) return;
    }

    setState(() => _enviando = true);
    try {
      await ref.read(movimientosRepoProvider).registrar(
            idInsumo: _idInsumo!,
            tipo: _tipo,
            cantidad: cantidad,
            idArea: _idArea!,
            observaciones:
                _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
          );
      // El stock cambió: refrescar insumos y alertas además de la lista.
      ref
        ..invalidate(insumosProvider)
        ..invalidate(insumosBajoStockProvider);
      widget.alRegistrar();
      if (mounted) {
        Navigator.pop(context);
        // Si la salida dejó el insumo en su punto de reorden (o debajo),
        // avisar aquí evita descubrirlo hasta el próximo pedido urgente.
        if (_tipo == TipoMovimiento.salida &&
            insumo != null &&
            quedaBajoMinimo(
              stock: insumo.stock,
              cantidad: cantidad,
              stockMinimo: insumo.stockMinimo,
            )) {
          mostrarAviso(context,
              'Registrado. "${insumo.nombre}" quedó bajo mínimo '
              '(${insumo.stock - cantidad} de ${insumo.stockMinimo}).');
        } else {
          mostrarExito(context, 'Movimiento registrado.');
        }
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final insumos = ref.watch(insumosProvider);
    final areas = ref.watch(areasProvider);
    final perfil = ref.watch(perfilActualProvider);
    final esAdmin = perfil?.esAdmin ?? false;

    return AlertDialog(
      title: const Text('Registrar movimiento'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<TipoMovimiento>(
                  segments: const [
                    ButtonSegment(
                        value: TipoMovimiento.entrada,
                        icon: Icon(Icons.arrow_downward),
                        label: Text('Entrada')),
                    ButtonSegment(
                        value: TipoMovimiento.salida,
                        icon: Icon(Icons.arrow_upward),
                        label: Text('Salida')),
                  ],
                  selected: {_tipo},
                  onSelectionChanged: (s) => setState(() => _tipo = s.first),
                ),
                const SizedBox(height: 16),
                insumos.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => const Text('No se pudo cargar insumos'),
                  data: (lista) => DropdownButtonFormField<String>(
                    initialValue: _idInsumo,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Insumo *'),
                    items: [
                      for (final i in lista)
                        DropdownMenuItem(
                          value: i.id,
                          child: Text('${i.nombre} (stock ${i.stock})',
                              overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _idInsumo = v),
                    validator: (v) => v == null ? 'Elige un insumo' : null,
                  ),
                ),
                const SizedBox(height: 12),
                if (esAdmin)
                  areas.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => const Text('No se pudo cargar áreas'),
                    data: (lista) => DropdownButtonFormField<String>(
                      initialValue: _idArea,
                      decoration: const InputDecoration(labelText: 'Área *'),
                      items: [
                        for (final a in lista)
                          DropdownMenuItem(value: a.id, child: Text(a.nombre)),
                      ],
                      onChanged: (v) => setState(() => _idArea = v),
                      validator: (v) => v == null ? 'Elige un área' : null,
                    ),
                  )
                else
                  // Empleado: área fija (la suya), solo informativa.
                  areas.maybeWhen(
                    data: (lista) {
                      final mia = lista.where((a) => a.id == _idArea);
                      return InputDecorator(
                        decoration: const InputDecoration(labelText: 'Área'),
                        child:
                            Text(mia.isEmpty ? '—' : mia.first.nombre),
                      );
                    },
                    orElse: () => const SizedBox.shrink(),
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cantidadCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Cantidad *', counterText: ''),
                  keyboardType: TextInputType.number,
                  // En web keyboardType no restringe nada: el formatter es
                  // el que de verdad impide letras, signos y decimales.
                  inputFormatters: [soloDigitos],
                  maxLength: 6,
                  validator: validarCantidad,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _obsCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Observaciones'),
                  maxLength: 300,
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
          onPressed: _enviando ? null : _registrar,
          child: const Text('Registrar'),
        ),
      ],
    );
  }
}
