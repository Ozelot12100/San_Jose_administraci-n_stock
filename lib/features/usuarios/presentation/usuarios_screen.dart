import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../auth/domain/perfil.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../data/usuarios_repo.dart';
import 'usuario_form_dialog.dart';

class UsuariosScreen extends ConsumerWidget {
  const UsuariosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarios = ref.watch(usuariosProvider);
    final areas = ref.watch(areasTodasProvider);
    final yo = ref.watch(perfilActualProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarUsuarioForm(context, ref),
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo usuario'),
      ),
      body: AsyncValueView(
        valor: usuarios,
        alReintentar: () => ref.invalidate(usuariosProvider),
        datos: (lista) {
          final nombresArea = {
            for (final a in areas.valueOrNull ?? []) a.id: a.nombre,
          };
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 88),
            itemCount: lista.length,
            itemBuilder: (_, i) => _UsuarioTile(
              perfil: lista[i],
              esYo: lista[i].id == yo?.id,
              nombreArea: nombresArea[lista[i].idArea],
            ),
          );
        },
      ),
    );
  }
}

class _UsuarioTile extends ConsumerWidget {
  const _UsuarioTile({
    required this.perfil,
    required this.esYo,
    this.nombreArea,
  });

  final Perfil perfil;
  final bool esYo;
  final String? nombreArea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: perfil.activo
              ? (perfil.esAdmin
                  ? colores.tertiaryContainer
                  : colores.primaryContainer)
              : colores.surfaceContainerHighest,
          child: Icon(
            perfil.esAdmin ? Icons.admin_panel_settings : Icons.person,
            color: perfil.activo ? null : Theme.of(context).disabledColor,
          ),
        ),
        title: Text('${perfil.nombreCompleto}${esYo ? ' (tú)' : ''}'),
        subtitle: Text([
          perfil.email,
          perfil.esAdmin ? 'Administrador' : 'Empleado',
          if (nombreArea != null) nombreArea!,
          if (!perfil.activo) 'INACTIVO',
        ].join(' · ')),
        trailing: PopupMenuButton<String>(
          onSelected: (accion) async {
            switch (accion) {
              case 'editar':
                await mostrarUsuarioForm(context, ref, perfil: perfil);
              case 'reset':
                await _resetearContrasena(context, ref);
              case 'toggle':
                try {
                  await ref.read(usuariosRepoProvider).actualizar(
                        id: perfil.id,
                        activo: !perfil.activo,
                      );
                  ref.invalidate(usuariosProvider);
                } catch (e) {
                  if (context.mounted) mostrarError(context, e);
                }
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'editar', child: Text('Editar')),
            const PopupMenuItem(
                value: 'reset', child: Text('Restablecer contraseña')),
            if (!esYo)
              PopupMenuItem(
                value: 'toggle',
                child: Text(perfil.activo ? 'Desactivar' : 'Reactivar'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _resetearContrasena(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    try {
      final password = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Restablecer contraseña de ${perfil.nombreCompleto}'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Contraseña temporal (mínimo 8)',
              helperText: 'El usuario deberá cambiarla al entrar.',
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('Restablecer'),
            ),
          ],
        ),
      );
      if (password == null || !context.mounted) return;
      try {
        await ref.read(usuariosRepoProvider).resetearContrasena(
              idUsuario: perfil.id,
              password: password,
            );
        if (context.mounted) {
          mostrarExito(context, 'Contraseña restablecida.');
        }
      } catch (e) {
        if (context.mounted) mostrarError(context, e);
      }
    } finally {
      controller.dispose();
    }
  }
}
