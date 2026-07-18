// ignore_for_file: invalid_annotation_target -- @JsonKey en constructores
// freezed es el patrón oficial; freezed lo propaga al código generado.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'movimiento.freezed.dart';
part 'movimiento.g.dart';

enum TipoMovimiento {
  @JsonValue('entrada')
  entrada,
  @JsonValue('salida')
  salida,
  @JsonValue('ajuste')
  ajuste,
}

extension TipoMovimientoX on TipoMovimiento {
  String get etiqueta => switch (this) {
        TipoMovimiento.entrada => 'Entrada',
        TipoMovimiento.salida => 'Salida',
        TipoMovimiento.ajuste => 'Ajuste',
      };
}

/// Modelo de dominio PURO: solo claves planas. El desanidado de los joins
/// de PostgREST (`insumos: {nombre}`, etc.) es asunto de la capa de datos
/// (aplanarMovimiento en movimientos_repo.dart), no del dominio.
@freezed
abstract class Movimiento with _$Movimiento {
  const factory Movimiento({
    required String id,
    required TipoMovimiento tipo,
    required int cantidad,
    @JsonKey(name: 'fecha_utc') required DateTime fechaUtc,
    @JsonKey(name: 'id_insumo') required String idInsumo,
    @JsonKey(name: 'id_usuario') required String idUsuario,
    @JsonKey(name: 'id_area') required String idArea,
    String? observaciones,
    // Nombres relacionados, aplanados por la capa de datos (pueden faltar).
    @JsonKey(name: 'insumo_nombre') String? insumoNombre,
    @JsonKey(name: 'area_nombre') String? areaNombre,
    @JsonKey(name: 'usuario_nombre') String? usuarioNombre,
  }) = _Movimiento;

  factory Movimiento.fromJson(Map<String, dynamic> json) =>
      _$MovimientoFromJson(json);
}
