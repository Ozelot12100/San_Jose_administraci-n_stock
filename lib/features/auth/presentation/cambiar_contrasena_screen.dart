import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import 'sesion_controller.dart';

/// Pantalla forzada cuando debe_cambiar_contrasena = true (primer login
/// tras el alta, tras un reset del admin, o tras la migración legacy).
///
/// Es la primera pantalla que ve todo usuario nuevo, así que sigue el mismo
/// lenguaje visual que el login en vez de ser un formulario suelto.
class CambiarContrasenaScreen extends ConsumerStatefulWidget {
  const CambiarContrasenaScreen({super.key});

  @override
  ConsumerState<CambiarContrasenaScreen> createState() =>
      _CambiarContrasenaScreenState();
}

class _CambiarContrasenaScreenState
    extends ConsumerState<CambiarContrasenaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nuevaCtrl = TextEditingController();
  final _confirmaCtrl = TextEditingController();
  bool _ocultar = true;
  bool _enviando = false;

  @override
  void dispose() {
    _nuevaCtrl.dispose();
    _confirmaCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(sesionProvider.notifier).cambiarContrasena(_nuevaCtrl.text);
      // El redirect del router saca de esta pantalla al limpiar la bandera.
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TarjetaApp(
                  padding: const EdgeInsets.all(32),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: MarcaSanJose(compacta: true)),
                        const SizedBox(height: 20),
                        Text('Cambia tu contraseña',
                            textAlign: TextAlign.center,
                            style: tema.textTheme.headlineSmall
                                ?.copyWith(color: tema.colorScheme.primary)),
                        const SizedBox(height: 4),
                        Text(
                          'Por seguridad debes definir una contraseña nueva '
                          'antes de continuar.',
                          textAlign: TextAlign.center,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 28),
                        CampoEtiquetado(
                          etiqueta: 'Contraseña nueva',
                          child: TextFormField(
                            key: const Key('campo_nueva'),
                            controller: _nuevaCtrl,
                            decoration: InputDecoration(
                              hintText: 'Mínimo 8 caracteres',
                              prefixIcon:
                                  const Icon(Icons.lock_outline, size: 20),
                              suffixIcon: IconButton(
                                tooltip: _ocultar ? 'Mostrar' : 'Ocultar',
                                icon: Icon(
                                    _ocultar
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20),
                                onPressed: () =>
                                    setState(() => _ocultar = !_ocultar),
                              ),
                            ),
                            obscureText: _ocultar,
                            autofillHints: const [AutofillHints.newPassword],
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.length < 8)
                                ? 'Mínimo 8 caracteres'
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        CampoEtiquetado(
                          etiqueta: 'Confirma la contraseña',
                          child: TextFormField(
                            key: const Key('campo_confirma'),
                            controller: _confirmaCtrl,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.lock_outline, size: 20),
                            ),
                            obscureText: _ocultar,
                            autofillHints: const [AutofillHints.newPassword],
                            onFieldSubmitted: (_) => _guardar(),
                            validator: (v) =>
                                v != _nuevaCtrl.text ? 'No coincide' : null,
                          ),
                        ),
                        const SizedBox(height: 28),
                        FilledButton(
                          onPressed: _enviando ? null : _guardar,
                          child: _enviando
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Guardar y continuar'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Salida por si alguien entró con la cuenta equivocada: sin esto
                // quedaría atrapado, porque el router no deja pasar de aquí.
                TextButton.icon(
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Cerrar sesión'),
                  onPressed: () => ref.read(sesionProvider.notifier).cerrarSesion(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
