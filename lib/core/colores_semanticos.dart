import 'package:flutter/material.dart';

/// Colores con significado de negocio que Material 3 no cubre: los tipos de
/// movimiento y la alerta de stock bajo. Viven en una ThemeExtension para que
/// las pantallas nunca escriban un hex a mano ni ramifiquen por brillo.
@immutable
class ColoresSemanticos extends ThemeExtension<ColoresSemanticos> {
  const ColoresSemanticos({
    required this.entrada,
    required this.entradaContenedor,
    required this.salida,
    required this.salidaContenedor,
    required this.ajuste,
    required this.ajusteContenedor,
    required this.alerta,
    required this.alertaContenedor,
  });

  final Color entrada;
  final Color entradaContenedor;
  final Color salida;
  final Color salidaContenedor;
  final Color ajuste;
  final Color ajusteContenedor;

  /// Stock bajo: ámbar de precaución, deliberadamente distinto del rojo de
  /// "salida" para que no se confunda un movimiento con una alerta.
  final Color alerta;
  final Color alertaContenedor;

  static const claro = ColoresSemanticos(
    entrada: Color(0xFF15803D),
    entradaContenedor: Color(0xFFDCFCE7),
    salida: Color(0xFFC62828),
    salidaContenedor: Color(0xFFFEE2E2),
    ajuste: Color(0xFF0E7490),
    ajusteContenedor: Color(0xFFCFFAFE),
    alerta: Color(0xFFC2410C),
    alertaContenedor: Color(0xFFFEF3C7),
  );

  static const oscuro = ColoresSemanticos(
    entrada: Color(0xFF4ADE80),
    entradaContenedor: Color(0xFF14351F),
    salida: Color(0xFFFF8A80),
    salidaContenedor: Color(0xFF3B1517),
    ajuste: Color(0xFF67E8F9),
    ajusteContenedor: Color(0xFF0B2E36),
    alerta: Color(0xFFFBBF24),
    alertaContenedor: Color(0xFF3A2A0B),
  );

  @override
  ColoresSemanticos copyWith({
    Color? entrada,
    Color? entradaContenedor,
    Color? salida,
    Color? salidaContenedor,
    Color? ajuste,
    Color? ajusteContenedor,
    Color? alerta,
    Color? alertaContenedor,
  }) {
    return ColoresSemanticos(
      entrada: entrada ?? this.entrada,
      entradaContenedor: entradaContenedor ?? this.entradaContenedor,
      salida: salida ?? this.salida,
      salidaContenedor: salidaContenedor ?? this.salidaContenedor,
      ajuste: ajuste ?? this.ajuste,
      ajusteContenedor: ajusteContenedor ?? this.ajusteContenedor,
      alerta: alerta ?? this.alerta,
      alertaContenedor: alertaContenedor ?? this.alertaContenedor,
    );
  }

  @override
  ColoresSemanticos lerp(ColoresSemanticos? other, double t) {
    if (other == null) return this;
    return ColoresSemanticos(
      entrada: Color.lerp(entrada, other.entrada, t)!,
      entradaContenedor:
          Color.lerp(entradaContenedor, other.entradaContenedor, t)!,
      salida: Color.lerp(salida, other.salida, t)!,
      salidaContenedor: Color.lerp(salidaContenedor, other.salidaContenedor, t)!,
      ajuste: Color.lerp(ajuste, other.ajuste, t)!,
      ajusteContenedor: Color.lerp(ajusteContenedor, other.ajusteContenedor, t)!,
      alerta: Color.lerp(alerta, other.alerta, t)!,
      alertaContenedor: Color.lerp(alertaContenedor, other.alertaContenedor, t)!,
    );
  }
}

/// Atajo: `context.semanticos.entrada`
extension ColoresSemanticosX on BuildContext {
  ColoresSemanticos get semanticos =>
      Theme.of(this).extension<ColoresSemanticos>() ?? ColoresSemanticos.claro;
}
