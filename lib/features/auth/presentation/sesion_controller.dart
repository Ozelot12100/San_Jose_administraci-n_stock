import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_clients.dart';
import '../domain/perfil.dart';

/// Estado de sesión de la app. El router decide con esto a dónde mandar
/// al usuario (login, cambio de contraseña obligatorio, o la app).
sealed class SesionEstado {
  const SesionEstado();
}

class SesionCargando extends SesionEstado {
  const SesionCargando();
}

class SesionAnonima extends SesionEstado {
  const SesionAnonima();
}

class SesionActiva extends SesionEstado {
  const SesionActiva(this.perfil);
  final Perfil perfil;
}

class SesionController extends Notifier<SesionEstado> {
  StreamSubscription<AuthState>? _sub;

  @override
  SesionEstado build() {
    final client = ref.watch(supabaseProvider);

    _sub?.cancel();
    _sub = client.auth.onAuthStateChange.listen((cambio) {
      switch (cambio.event) {
        case AuthChangeEvent.signedOut:
          state = const SesionAnonima();
        case AuthChangeEvent.initialSession:
        case AuthChangeEvent.signedIn:
          _cargarPerfil();
        default:
          break; // tokenRefreshed/userUpdated no cambian la identidad
      }
    });
    ref.onDispose(() => _sub?.cancel());

    // onAuthStateChange emite initialSession al suscribirse; mientras tanto:
    return const SesionCargando();
  }

  Future<void> _cargarPerfil() async {
    final client = ref.read(supabaseProvider);
    final user = client.auth.currentUser;
    if (user == null) {
      state = const SesionAnonima();
      return;
    }
    try {
      final fila = await client
          .from('perfiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (fila == null || fila['activo'] != true) {
        // Cuenta sin perfil o desactivada: no hay nada que hacer dentro.
        await client.auth.signOut();
        state = const SesionAnonima();
        return;
      }
      state = SesionActiva(Perfil.fromJson(fila));
    } catch (_) {
      // Sin red u otro fallo: mejor anónimo que colgado en "cargando".
      state = const SesionAnonima();
    }
  }

  Future<void> iniciarSesion(String email, String password) async {
    final client = ref.read(supabaseProvider);
    await client.auth.signInWithPassword(email: email.trim(), password: password);
    // onAuthStateChange(signedIn) dispara _cargarPerfil.
  }

  Future<void> cerrarSesion() async {
    await ref.read(supabaseProvider).auth.signOut();
  }

  /// Cambia la contraseña del usuario actual y limpia la bandera de
  /// cambio obligatorio (RPC marcar_contrasena_cambiada).
  Future<void> cambiarContrasena(String nueva) async {
    final client = ref.read(supabaseProvider);
    await client.auth.updateUser(UserAttributes(password: nueva));
    await client.rpc('marcar_contrasena_cambiada');
    await _cargarPerfil();
  }
}

final sesionProvider =
    NotifierProvider<SesionController, SesionEstado>(SesionController.new);

/// Perfil actual o null (atajo para las pantallas).
final perfilActualProvider = Provider<Perfil?>((ref) {
  final sesion = ref.watch(sesionProvider);
  return sesion is SesionActiva ? sesion.perfil : null;
});
