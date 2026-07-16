// ignore_for_file: invalid_annotation_target -- @JsonKey en constructores
// freezed es el patrón oficial; freezed lo propaga al código generado.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'insumo.freezed.dart';
part 'insumo.g.dart';

@freezed
class Insumo with _$Insumo {
  const Insumo._();

  const factory Insumo({
    required String id,
    required String nombre,
    String? descripcion,
    String? unidad,
    required int stock,
    @JsonKey(name: 'stock_minimo') required int stockMinimo,
    @JsonKey(name: 'id_proveedor') String? idProveedor,
    // Nombre embebido desde PostgREST: proveedores(nombre)
    @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
    String? proveedorNombre,
    required bool activo,
  }) = _Insumo;

  factory Insumo.fromJson(Map<String, dynamic> json) => _$InsumoFromJson(json);

  bool get bajoStock => stock <= stockMinimo;
}

String? _nombreEmbebido(Object? json) => switch (json) {
      {'nombre': final String n} => n,
      _ => null,
    };
