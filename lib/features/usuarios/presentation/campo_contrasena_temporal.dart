import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/contrasenas.dart';
import '../../../core/validadores.dart';

/// Campo de contraseña temporal para alta y reset de usuarios.
///
/// Visible a propósito (el admin la dicta en voz alta o la copia), con
/// botón de generar (12 caracteres, sin ambiguos) y de copiar. El botón
/// de copiar confirma con un cambio de icono breve, como el patrón
/// "Copiado" de family-hub.
class CampoContrasenaTemporal extends StatefulWidget {
  const CampoContrasenaTemporal({super.key, required this.controller});
  final TextEditingController controller;

  @override
  State<CampoContrasenaTemporal> createState() =>
      _CampoContrasenaTemporalState();
}

class _CampoContrasenaTemporalState extends State<CampoContrasenaTemporal> {
  bool _copiada = false;

  Future<void> _copiar() async {
    if (widget.controller.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.controller.text));
    if (!mounted) return;
    setState(() => _copiada = true);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _copiada = false);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      decoration: InputDecoration(
        labelText: 'Contraseña temporal *',
        helperText: 'Deberá cambiarla en su primer acceso.',
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Generar',
              icon: const Icon(Icons.casino_outlined, size: 20),
              onPressed: () =>
                  widget.controller.text = generarContrasenaTemporal(),
            ),
            IconButton(
              tooltip: _copiada ? 'Copiada' : 'Copiar',
              icon: Icon(
                _copiada ? Icons.check : Icons.copy_outlined,
                size: 20,
              ),
              onPressed: _copiar,
            ),
          ],
        ),
      ),
      validator: validarPassword,
    );
  }
}
