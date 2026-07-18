import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/validadores.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../../movimientos/data/movimientos_repo.dart';
import '../data/insumos_repo.dart';
import '../domain/insumo.dart';

/// Ajuste por conteo físico (solo admin): fija el stock a un valor absoluto
/// y deja rastro 'ajuste' en el ledger. Era el único camino del backend sin
/// UI: sin esto, un error de captura no se podía corregir desde la app.
Future<void> mostrarAjustarStock(BuildContext context, WidgetRef ref,
    {required Insumo insumo}) {
  return showDialog(
    context: context,
    builder: (_) => _AjustarStockDialog(insumo: insumo),
  );
}

class _AjustarStockDialog extends ConsumerStatefulWidget {
  const _AjustarStockDialog({required this.insumo});
  final Insumo insumo;

  @override
  ConsumerState<_AjustarStockDialog> createState() =>
      _AjustarStockDialogState();
}

class _AjustarStockDialogState extends ConsumerState<_AjustarStockDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _stockCtrl =
      TextEditingController(text: '${widget.insumo.stock}');
  late final _obsCtrl = TextEditingController();
  String? _idArea;
  bool _enviando = false;

  @override
  void dispose() {
    _stockCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  /// Además de los límites numéricos, el ajuste exige un valor DISTINTO:
  /// la RPC lo rechazaría ('sin_cambio'), mejor avisar antes de enviar.
  String? _validarNuevoStock(String? v) {
    final error = validarEnteroDeStock(v);
    if (error != null) return error;
    if (int.parse(v!) == widget.insumo.stock) {
      return 'El stock ya es ${widget.insumo.stock}';
    }
    return null;
  }

  Future<void> _ajustar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(movimientosRepoProvider).ajustarStock(
            idInsumo: widget.insumo.id,
            idArea: _idArea!,
            nuevoStock: int.parse(_stockCtrl.text),
            observaciones:
                _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
          );
      ref
        ..invalidate(insumosProvider)
        ..invalidate(insumosBajoStockProvider)
        ..invalidate(movimientosProvider);
      if (mounted) {
        Navigator.pop(context);
        mostrarExito(context, 'Stock ajustado.');
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(areasProvider);
    final tema = Theme.of(context);

    return AlertDialog(
      title: const Text('Ajustar stock'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.insumo.nombre, style: tema.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Stock actual: ${widget.insumo.stock}'
                  '${widget.insumo.unidad != null ? ' ${widget.insumo.unidad}' : ''}. '
                  'La diferencia quedará en el historial como un ajuste.',
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _stockCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                      labelText: 'Stock real contado *', counterText: ''),
                  keyboardType: TextInputType.number,
                  inputFormatters: [soloDigitos],
                  maxLength: 6,
                  validator: _validarNuevoStock,
                ),
                const SizedBox(height: 12),
                areas.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => const Text('No se pudo cargar áreas'),
                  data: (lista) => DropdownButtonFormField<String>(
                    initialValue: _idArea,
                    decoration: const InputDecoration(
                      labelText: 'Área donde se contó *',
                    ),
                    items: [
                      for (final a in lista)
                        DropdownMenuItem(value: a.id, child: Text(a.nombre)),
                    ],
                    onChanged: (v) => setState(() => _idArea = v),
                    validator: (v) => v == null ? 'Elige el área' : null,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _obsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Motivo',
                    hintText: 'Conteo físico, merma, corrección...',
                  ),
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
          onPressed: _enviando ? null : _ajustar,
          child: const Text('Ajustar'),
        ),
      ],
    );
  }
}
