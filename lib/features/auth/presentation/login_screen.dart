import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import 'sesion_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _ocultar = true;
  bool _enviando = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref
          .read(sesionProvider.notifier)
          .iniciarSesion(_emailCtrl.text, _passwordCtrl.text);
      // La navegación la hace el redirect del router al cambiar la sesión.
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
            child: TarjetaApp(
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: MarcaSanJose(compacta: true)),
                    const SizedBox(height: 20),
                    Text('Inventario San José',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.headlineSmall
                            ?.copyWith(color: tema.colorScheme.primary)),
                    const SizedBox(height: 4),
                    Text('Acceso al sistema de gestión',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        )),
                    const SizedBox(height: 28),
                    _Campo(
                      etiqueta: 'Correo electrónico',
                      child: TextFormField(
                        key: const Key('campo_email'),
                        controller: _emailCtrl,
                        decoration: const InputDecoration(
                          hintText: 'usuario@clinicasanjose.com',
                          prefixIcon: Icon(Icons.mail_outline, size: 20),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Escribe un correo válido'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Campo(
                      etiqueta: 'Contraseña',
                      child: TextFormField(
                        key: const Key('campo_password'),
                        controller: _passwordCtrl,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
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
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _entrar(),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Escribe tu contraseña'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _enviando ? null : _entrar,
                      child: _enviando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Iniciar sesión'),
                    ),
                    const SizedBox(height: 16),
                    // Sin "¿olvidaste tu contraseña?": no hay recuperación por
                    // correo. Es el administrador quien restablece contraseñas.
                    Text(
                      '¿Olvidaste tu contraseña? Pídele a un administrador '
                      'que la restablezca.',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta siempre visible sobre el campo: el sistema de diseño lo exige para
/// evitar perder el contexto durante la captura de datos.
class _Campo extends StatelessWidget {
  const _Campo({required this.etiqueta, required this.child});
  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text(etiqueta, style: Theme.of(context).textTheme.labelMedium),
        ),
        child,
      ],
    );
  }
}
