import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../auth/domain/perfil.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../data/usuarios_repo.dart';

Future<void> mostrarUsuarioForm(BuildContext context, WidgetRef ref,
    {Perfil? perfil}) {
  return showDialog(
    context: context,
    builder: (_) => _UsuarioFormDialog(perfil: perfil),
  );
}

class _UsuarioFormDialog extends ConsumerStatefulWidget {
  const _UsuarioFormDialog({this.perfil});
  final Perfil? perfil; // null = alta

  @override
  ConsumerState<_UsuarioFormDialog> createState() => _UsuarioFormDialogState();
}

class _UsuarioFormDialogState extends ConsumerState<_UsuarioFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nombreCtrl =
      TextEditingController(text: widget.perfil?.nombreCompleto ?? '');
  late final _emailCtrl =
      TextEditingController(text: widget.perfil?.email ?? '');
  late final _passwordCtrl = TextEditingController();
  late RolUsuario _rol = widget.perfil?.rol ?? RolUsuario.empleado;
  String? _idArea;
  bool _enviando = false;

  bool get _esAlta => widget.perfil == null;

  @override
  void initState() {
    super.initState();
    _idArea = widget.perfil?.idArea;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      final repo = ref.read(usuariosRepoProvider);
      if (_esAlta) {
        await repo.crear(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          nombreCompleto: _nombreCtrl.text,
          rol: _rol,
          idArea: _rol == RolUsuario.empleado ? _idArea : null,
        );
      } else {
        await repo.actualizar(
          id: widget.perfil!.id,
          nombreCompleto: _nombreCtrl.text,
          rol: _rol,
          idArea: _idArea,
        );
      }
      ref.invalidate(usuariosProvider);
      if (mounted) {
        Navigator.pop(context);
        mostrarExito(
            context,
            _esAlta
                ? 'Usuario creado. Deberá cambiar su contraseña al entrar.'
                : 'Usuario actualizado.');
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

    return AlertDialog(
      title: Text(_esAlta ? 'Nuevo usuario' : 'Editar usuario'),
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
                  decoration:
                      const InputDecoration(labelText: 'Nombre completo *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  enabled: _esAlta, // el correo es la identidad: no se edita
                  decoration: const InputDecoration(labelText: 'Correo *'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Correo inválido'
                      : null,
                ),
                if (_esAlta) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Contraseña temporal *',
                      helperText: 'Deberá cambiarla en su primer acceso.',
                    ),
                    validator: (v) => (v == null || v.length < 8)
                        ? 'Mínimo 8 caracteres'
                        : null,
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<RolUsuario>(
                  initialValue: _rol,
                  decoration: const InputDecoration(labelText: 'Rol *'),
                  items: const [
                    DropdownMenuItem(
                        value: RolUsuario.administrador,
                        child: Text('Administrador')),
                    DropdownMenuItem(
                        value: RolUsuario.empleado, child: Text('Empleado')),
                  ],
                  onChanged: (v) => setState(() => _rol = v!),
                ),
                const SizedBox(height: 12),
                if (_rol == RolUsuario.empleado)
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
                      validator: (v) =>
                          v == null ? 'Un empleado necesita área' : null,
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
          child: Text(_esAlta ? 'Crear' : 'Guardar'),
        ),
      ],
    );
  }
}
