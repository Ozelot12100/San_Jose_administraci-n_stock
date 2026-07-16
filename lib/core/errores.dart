import 'package:supabase_flutter/supabase_flutter.dart';

/// Traduce errores técnicos (Auth, PostgREST, RPC, Edge Functions) a mensajes
/// accionables en español. Los códigos `x_y:` provienen de las RAISE EXCEPTION
/// de las funciones SQL (0003_rpc.sql) y de las Edge Functions.
String mensajeDeError(Object error) {
  if (error is AuthException) {
    return switch (error.code) {
      'invalid_credentials' => 'Correo o contraseña incorrectos.',
      'user_banned' => 'Este usuario está bloqueado.',
      'over_request_rate_limit' =>
        'Demasiados intentos. Espera un minuto y vuelve a intentar.',
      _ => 'Error de autenticación: ${error.message}',
    };
  }
  if (error is PostgrestException) {
    final msj = error.message;
    if (msj.contains('stock_insuficiente')) {
      return 'Stock insuficiente para esa salida.';
    }
    if (msj.contains('area_no_autorizada')) {
      return 'Solo puedes registrar movimientos en tu propia área.';
    }
    if (msj.contains('usuario_inactivo') || msj.contains('sin_perfil')) {
      return 'Tu usuario está desactivado. Contacta al administrador.';
    }
    if (msj.contains('area_invalida')) return 'El área seleccionada no es válida.';
    if (msj.contains('insumo_inexistente')) return 'El insumo ya no existe o está inactivo.';
    if (msj.contains('sin_cambio')) return 'El stock ya tiene ese valor.';
    if (msj.contains('no_autorizado')) return 'No tienes permiso para esta operación.';
    if (error.code == '23505') return 'Ya existe un registro con ese nombre.';
    if (error.code == '23503') {
      return 'No se puede completar: hay registros que dependen de este elemento.';
    }
    return 'Error de datos: $msj';
  }
  if (error is FunctionException) {
    final detalle = switch (error.details) {
      {'error': final String e} => e,
      _ => null,
    };
    return switch (detalle) {
      'no_autorizado' => 'Solo un administrador puede hacer esto.',
      'email_invalido' => 'El correo no es válido.',
      'area_requerida_para_empleado' => 'Un empleado necesita un área asignada.',
      'usuario_inexistente' => 'El usuario no existe en esta clínica.',
      final String d when d.startsWith('password_corta') =>
        'La contraseña debe tener al menos 8 caracteres.',
      final String d when d.startsWith('auth:') =>
        d.contains('already been registered')
            ? 'Ya existe un usuario con ese correo.'
            : 'Error al crear la cuenta: ${d.substring(5).trim()}',
      _ => 'Error del servidor (${error.status}).',
    };
  }
  return 'Ocurrió un error inesperado. Revisa tu conexión e inténtalo de nuevo.';
}
