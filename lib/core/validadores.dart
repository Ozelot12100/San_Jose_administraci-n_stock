import 'package:flutter/services.dart';

/// Validadores y límites compartidos por todos los formularios.
///
/// La BD tiene topes espejo MÁS generosos (0004_validaciones.sql): aquí se
/// corta antes y con mensaje claro; allá se corta aunque el cliente falle.
/// En web `keyboardType` NO restringe nada (teclado completo), así que los
/// campos numéricos necesitan [soloDigitos] además del validador.
abstract final class Limites {
  /// Tope de una cantidad por movimiento y del stock mínimo (espejo en BD:
  /// movimientos_cantidad_max / insumos_stock_minimo_max = 1,000,000).
  static const cantidadMax = 999999;

  static const nombreMax = 100; // insumos, áreas, proveedores, personas
  static const unidadMax = 20;
  static const telefonoMax = 20;
  static const passwordMin = 8; // alineado con config.toml y Edge Functions
}

/// Solo dígitos: en campos de cantidad evita `-`, `.`, `e` y letras de raíz.
final soloDigitos = FilteringTextInputFormatter.digitsOnly;

/// Misma regex que la Edge Function (_shared/validacion.ts): pide un punto
/// en el dominio, así `a@b` se rechaza aquí y no tras el round-trip.
final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Cantidad de un movimiento: obligatoria, entera, 1..[Limites.cantidadMax].
String? validarCantidad(String? v) {
  final n = int.tryParse(v ?? '');
  if (n == null || n <= 0) return 'Escribe una cantidad mayor a 0';
  if (n > Limites.cantidadMax) return 'Máximo ${Limites.cantidadMax}';
  return null;
}

/// Enteros de stock (mínimo/inicial/conteo): 0..[Limites.cantidadMax].
String? validarEnteroDeStock(String? v) {
  final n = int.tryParse(v ?? '');
  if (n == null || n < 0) return 'Escribe un número (0 o más)';
  if (n > Limites.cantidadMax) return 'Máximo ${Limites.cantidadMax}';
  return null;
}

/// Nombre obligatorio no vacío (el maxLength del campo capa la longitud).
String? validarNombre(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Obligatorio' : null;

/// Correo con la misma vara que el backend.
String? validarEmail(String? v) =>
    (v == null || !_emailRe.hasMatch(v.trim())) ? 'Correo inválido' : null;

/// Teléfono OPCIONAL: si se escribe, dígitos/espacios/+-() y 7+ dígitos.
/// "no tengo" deja de ser un teléfono válido.
String? validarTelefono(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return null;
  if (!RegExp(r'^[0-9+\-() ]+$').hasMatch(t)) {
    return 'Solo números, espacios y + - ( )';
  }
  final digitos = t.replaceAll(RegExp(r'[^0-9]'), '');
  if (digitos.length < 7) return 'Muy corto para ser un teléfono';
  return null;
}

String? validarPassword(String? v) =>
    (v == null || v.length < Limites.passwordMin)
        ? 'Mínimo ${Limites.passwordMin} caracteres'
        : null;

/// Una salida "grande" merece confirmación explícita: más de la mitad del
/// stock disponible. Con stocks chicos (< 10) no molesta: equivocarse ahí
/// es difícil y la confirmación sería puro ruido.
bool esSalidaGrande({required int stock, required int cantidad}) =>
    stock >= 10 && cantidad * 2 > stock;

/// Tras una salida, ¿el insumo queda en o bajo su punto de reorden?
/// (Solo tiene sentido avisar si hay un mínimo configurado.)
bool quedaBajoMinimo({
  required int stock,
  required int cantidad,
  required int stockMinimo,
}) =>
    stockMinimo > 0 && (stock - cantidad) <= stockMinimo;
