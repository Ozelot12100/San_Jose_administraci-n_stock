import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../../auth/domain/perfil.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../../catalogos/data/catalogos_repo.dart';
import '../data/usuarios_repo.dart';
import 'campo_contrasena_temporal.dart';
import 'usuario_form_dialog.dart';

class UsuariosScreen extends ConsumerWidget {
  const UsuariosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarios = ref.watch(usuariosProvider);
    final areas = ref.watch(areasTodasProvider);
    final yo = ref.watch(perfilActualProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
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
            for (final a in areas.value ?? []) a.id: a.nombre,
          };
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              ContenidoPagina(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EncabezadoPagina(
                      titulo: 'Usuarios',
                      subtitulo: '${lista.length} '
                          '${lista.length == 1 ? 'persona' : 'personas'} '
                          'con acceso a esta clínica.',
                    ),
                    for (final p in lista)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TarjetaUsuario(
                          perfil: p,
                          esYo: p.id == yo?.id,
                          nombreArea: nombresArea[p.idArea],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaUsuario extends ConsumerWidget {
  const _TarjetaUsuario({
    required this.perfil,
    required this.esYo,
    this.nombreArea,
  });

  final Perfil perfil;
  final bool esYo;
  final String? nombreArea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final inactivo = !perfil.activo;

    return TarjetaApp(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: inactivo
                  ? colores.surfaceContainerHigh
                  : (perfil.esAdmin
                      ? colores.secondaryContainer
                      : colores.primaryContainer),
              shape: BoxShape.circle,
            ),
            child: Icon(
              perfil.esAdmin
                  ? Icons.admin_panel_settings_outlined
                  : Icons.person_outline,
              size: 20,
              color: inactivo
                  ? colores.onSurfaceVariant
                  : (perfil.esAdmin
                      ? colores.onSecondaryContainer
                      : colores.primary),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${perfil.nombreCompleto}${esYo ? ' (tú)' : ''}',
                        style: tema.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (inactivo) ...[
                      const SizedBox(width: 8),
                      ChipEstado(
                        texto: 'Inactivo',
                        color: colores.onSurfaceVariant,
                        fondo: colores.surfaceContainerHigh,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    perfil.email,
                    perfil.esAdmin ? 'Administrador' : 'Empleado',
                    if (nombreArea != null) nombreArea!,
                  ].join(' · '),
                  style: tema.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20),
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
        ],
      ),
    );
  }

  Future<void> _resetearContrasena(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    try {
      // Form de verdad: un reset con contraseña vacía o corta ya no viaja
      // al servidor solo para volver rechazado.
      final password = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Restablecer contraseña de ${perfil.nombreCompleto}'),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 400,
              child: CampoContrasenaTemporal(controller: controller),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, controller.text);
                }
              },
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
