// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insumo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Insumo _$InsumoFromJson(Map<String, dynamic> json) => _Insumo(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  descripcion: json['descripcion'] as String?,
  unidad: json['unidad'] as String?,
  stock: (json['stock'] as num).toInt(),
  stockMinimo: (json['stock_minimo'] as num).toInt(),
  idProveedor: json['id_proveedor'] as String?,
  proveedorNombre: json['proveedor_nombre'] as String?,
  activo: json['activo'] as bool,
);

Map<String, dynamic> _$InsumoToJson(_Insumo instance) => <String, dynamic>{
  'id': instance.id,
  'nombre': instance.nombre,
  'descripcion': instance.descripcion,
  'unidad': instance.unidad,
  'stock': instance.stock,
  'stock_minimo': instance.stockMinimo,
  'id_proveedor': instance.idProveedor,
  'proveedor_nombre': instance.proveedorNombre,
  'activo': instance.activo,
};
