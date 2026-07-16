// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insumo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InsumoImpl _$$InsumoImplFromJson(Map<String, dynamic> json) => _$InsumoImpl(
  id: json['id'] as String,
  nombre: json['nombre'] as String,
  descripcion: json['descripcion'] as String?,
  unidad: json['unidad'] as String?,
  stock: (json['stock'] as num).toInt(),
  stockMinimo: (json['stock_minimo'] as num).toInt(),
  idProveedor: json['id_proveedor'] as String?,
  proveedorNombre: _leerProveedor(json, 'proveedores') as String?,
  activo: json['activo'] as bool,
);

Map<String, dynamic> _$$InsumoImplToJson(_$InsumoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'descripcion': instance.descripcion,
      'unidad': instance.unidad,
      'stock': instance.stock,
      'stock_minimo': instance.stockMinimo,
      'id_proveedor': instance.idProveedor,
      'proveedores': instance.proveedorNombre,
      'activo': instance.activo,
    };
