import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../../core/tema_controller.dart';
import '../../../core/validadores.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../../catalogos/domain/area.dart';

/// Mi cuenta: identidad, apariencia y seguridad del usuario actual.
/// Misma organización que la página /account de family-hub (Perfil →
/// Seguridad → Apariencia → Sesión), sin zona de peligro: los perfiles
/// de esta app no se borran por diseño (el ledger los referencia).
class CuentaScreen extends ConsumerWidget {
  const CuentaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(perfilActualProvider);
    final areas = ref.watch(areasTodasProvider);
    if (perfil == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    String? nombreArea;
    for (final a in areas.value ?? const <Area>[]) {
      if (a.id == perfil.idArea) nombreArea = a.nombre;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        children: [
          ContenidoPagina(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EncabezadoPagina(
                  titulo: 'Mi cuenta',
                  subtitulo:
                      'Tu información, la apariencia de la app y tu contraseña.',
                ),
                _SeccionPerfil(
                  nombre: perfil.nombreCompleto,
                  email: perfil.email,
                  rol: perfil.esAdmin ? 'Administrador' : 'Empleado',
                  area: nombreArea,
                ),
                const SizedBox(height: 12),
                const _SeccionApariencia(),
                const SizedBox(height: 12),
                const _SeccionSeguridad(),
                const SizedBox(height: 12),
                TarjetaApp(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('Sesión',
                            style: Theme.of(context).textTheme.titleSmall),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text('Cerrar sesión'),
                        onPressed: () =>
                            ref.read(sesionProvider.notifier).cerrarSesion(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeccionPerfil extends StatelessWidget {
  const _SeccionPerfil({
    required this.nombre,
    required this.email,
    required this.rol,
    this.area,
  });

  final String nombre;
  final String email;
  final String rol;
  final String? area;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return TarjetaApp(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Perfil', style: tema.textTheme.titleSmall),
          const SizedBox(height: 12),
          _Dato(etiqueta: 'Nombre', valor: nombre),
          _Dato(etiqueta: 'Correo', valor: email),
          _Dato(etiqueta: 'Rol', valor: rol),
          if (area != null) _Dato(etiqueta: 'Área', valor: area!),
          const SizedBox(height: 4),
          Text(
            'Estos datos los gestiona un administrador.',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.etiqueta, required this.valor});
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(etiqueta, style: tema.textTheme.bodySmall),
          ),
          Expanded(
            child: Text(valor, style: tema.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _SeccionApariencia extends ConsumerWidget {
  const _SeccionApariencia();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final modo = ref.watch(temaProvider);
    return TarjetaApp(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Apariencia', style: tema.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text('Tema de la aplicación en este dispositivo.',
              style: tema.textTheme.bodySmall),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('Sistema')),
              ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Claro')),
              ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Oscuro')),
            ],
            selected: {modo},
            onSelectionChanged: (s) =>
                ref.read(temaProvider.notifier).fijar(s.first),
          ),
        ],
      ),
    );
  }
}

class _SeccionSeguridad extends ConsumerStatefulWidget {
  const _SeccionSeguridad();

  @override
  ConsumerState<_SeccionSeguridad> createState() => _SeccionSeguridadState();
}

class _SeccionSeguridadState extends ConsumerState<_SeccionSeguridad> {
  final _formKey = GlobalKey<FormState>();
  final _actualCtrl = TextEditingController();
  final _nuevaCtrl = TextEditingController();
  final _confirmaCtrl = TextEditingController();
  bool _ocultar = true;
  bool _enviando = false;

  @override
  void dispose() {
    _actualCtrl.dispose();
    _nuevaCtrl.dispose();
    _confirmaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cambiar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ref.read(sesionProvider.notifier).cambiarContrasenaVerificando(
            actual: _actualCtrl.text,
            nueva: _nuevaCtrl.text,
          );
      if (mounted) {
        _actualCtrl.clear();
        _nuevaCtrl.clear();
        _confirmaCtrl.clear();
        mostrarExito(context, 'Contraseña actualizada.');
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      // En este contexto el invalid_credentials genérico confunde: la que
      // falló es la contraseña ACTUAL, no el login.
      if (e.code == 'invalid_credentials') {
        mostrarError(context, 'La contraseña actual no es correcta.');
      } else {
        mostrarError(context, e);
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return TarjetaApp(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Seguridad', style: tema.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Para cambiar tu contraseña confirma primero la actual.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _actualCtrl,
              decoration: InputDecoration(
                labelText: 'Contraseña actual',
                suffixIcon: IconButton(
                  tooltip: _ocultar ? 'Mostrar' : 'Ocultar',
                  icon: Icon(
                      _ocultar
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20),
                  onPressed: () => setState(() => _ocultar = !_ocultar),
                ),
              ),
              obscureText: _ocultar,
              autofillHints: const [AutofillHints.password],
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Escribe tu contraseña' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nuevaCtrl,
              decoration: const InputDecoration(
                labelText: 'Contraseña nueva',
                hintText: 'Mínimo ${Limites.passwordMin} caracteres',
              ),
              obscureText: _ocultar,
              autofillHints: const [AutofillHints.newPassword],
              validator: validarPassword,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmaCtrl,
              decoration:
                  const InputDecoration(labelText: 'Confirma la nueva'),
              obscureText: _ocultar,
              autofillHints: const [AutofillHints.newPassword],
              onFieldSubmitted: (_) => _cambiar(),
              validator: (v) => v != _nuevaCtrl.text ? 'No coincide' : null,
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _enviando ? null : _cambiar,
                child: _enviando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Cambiar contraseña'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
