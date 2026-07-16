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
    @JsonKey(name: 'proveedores', readValue: _leerProveedor)
    String? proveedorNombre,
    required bool activo,
  }) = _Insumo;

  factory Insumo.fromJson(Map<String, dynamic> json) => _$InsumoFromJson(json);

  bool get bajoStock => stock <= stockMinimo;
}

/// El proveedor llega en dos formas distintas y hay que aceptar las dos:
///
///  - `insumos` con el join de PostgREST -> anidado: `proveedores: {nombre: X}`
///  - la vista `insumos_bajo_stock`       -> columna plana: `proveedor_nombre`
///
/// Leer solo la anidada hacía que TODAS las alertas del panel dijeran "sin
/// proveedor", que es justo la pantalla desde la que se pide material.
Object? _leerProveedor(Map<dynamic, dynamic> json, String key) =>
    switch (json['proveedores']) {
      {'nombre': final String n} => n,
      _ => json['proveedor_nombre'],
    };
