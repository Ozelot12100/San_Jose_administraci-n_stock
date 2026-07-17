import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;

import '../../../core/supabase_clients.dart';
import '../../auth/domain/perfil.dart';

/// Gestión de usuarios (solo administradores; RLS y las Edge Functions
/// vuelven a validar en el servidor).
class UsuariosRepo {
  UsuariosRepo(this._ref);
  final Ref _ref;

  Future<List<Perfil>> listar() async {
    final filas = await _ref
        .read(supabaseProvider)
        .from('perfiles')
        .select()
        .order('nombre_completo', ascending: true);
    return filas.map(Perfil.fromJson).toList();
  }

  /// Alta vía Edge Function (requiere service_role del lado del servidor).
  Future<void> crear({
    required String email,
    required String password,
    required String nombreCompleto,
    required RolUsuario rol,
    String? idArea,
  }) async {
    final res =
        await _ref.read(supabaseProvider).functions.invoke('crear-usuario', body: {
      'email': email,
      'password': password,
      'nombre_completo': nombreCompleto,
      'rol': rol.name,
      'id_area': idArea,
    });
    if (res.status != 201) {
      // Mismo tipo que lanza functions.invoke en errores 4xx/5xx: TODO fallo
      // de Edge Function viaja como FunctionException y core/errores.dart lo
      // traduce en un único lugar (antes este camino lanzaba StateError y el
      // usuario veía "error inesperado" en vez del mensaje específico).
      throw FunctionException(status: res.status, details: res.data);
    }
  }

  Future<void> resetearContrasena({
    required String idUsuario,
    required String password,
  }) async {
    final res = await _ref
        .read(supabaseProvider)
        .functions
        .invoke('resetear-contrasena', body: {
      'id_usuario': idUsuario,
      'password': password,
    });
    if (res.status != 200) {
      throw FunctionException(status: res.status, details: res.data);
    }
  }

  /// Rol/área/activo se editan directo en perfiles (política RLS de admin).
  Future<void> actualizar({
    required String id,
    RolUsuario? rol,
    String? idArea,
    bool? activo,
    String? nombreCompleto,
  }) async {
    final cambios = <String, dynamic>{
      if (rol != null) 'rol': rol.name,
      if (idArea != null) 'id_area': idArea,
      if (activo != null) 'activo': activo,
      if (nombreCompleto != null) 'nombre_completo': nombreCompleto.trim(),
    };
    if (cambios.isEmpty) return;
    await _ref
        .read(supabaseProvider)
        .from('perfiles')
        .update(cambios)
        .eq('id', id);
  }
}

final usuariosRepoProvider = Provider<UsuariosRepo>(UsuariosRepo.new);

final usuariosProvider = FutureProvider<List<Perfil>>(
  (ref) => ref.watch(usuariosRepoProvider).listar(),
);
