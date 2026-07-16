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

@freezed
class Movimiento with _$Movimiento {
  const factory Movimiento({
    required String id,
    required TipoMovimiento tipo,
    required int cantidad,
    @JsonKey(name: 'fecha_utc') required DateTime fechaUtc,
    @JsonKey(name: 'id_insumo') required String idInsumo,
    @JsonKey(name: 'id_usuario') required String idUsuario,
    @JsonKey(name: 'id_area') required String idArea,
    String? observaciones,
    // Nombres embebidos desde PostgREST (pueden faltar según el select)
    @JsonKey(name: 'insumos', fromJson: _nombre) String? insumoNombre,
    @JsonKey(name: 'areas', fromJson: _nombre) String? areaNombre,
    @JsonKey(name: 'perfiles', fromJson: _nombreCompleto) String? usuarioNombre,
  }) = _Movimiento;

  factory Movimiento.fromJson(Map<String, dynamic> json) =>
      _$MovimientoFromJson(json);
}

String? _nombre(Object? json) => switch (json) {
      {'nombre': final String n} => n,
      _ => null,
    };

String? _nombreCompleto(Object? json) => switch (json) {
      {'nombre_completo': final String n} => n,
      _ => null,
    };
