// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movimiento.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MovimientoImpl _$$MovimientoImplFromJson(Map<String, dynamic> json) =>
    _$MovimientoImpl(
      id: json['id'] as String,
      tipo: $enumDecode(_$TipoMovimientoEnumMap, json['tipo']),
      cantidad: (json['cantidad'] as num).toInt(),
      fechaUtc: DateTime.parse(json['fecha_utc'] as String),
      idInsumo: json['id_insumo'] as String,
      idUsuario: json['id_usuario'] as String,
      idArea: json['id_area'] as String,
      observaciones: json['observaciones'] as String?,
      insumoNombre: json['insumo_nombre'] as String?,
      areaNombre: json['area_nombre'] as String?,
      usuarioNombre: json['usuario_nombre'] as String?,
    );

Map<String, dynamic> _$$MovimientoImplToJson(_$MovimientoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tipo': _$TipoMovimientoEnumMap[instance.tipo]!,
      'cantidad': instance.cantidad,
      'fecha_utc': instance.fechaUtc.toIso8601String(),
      'id_insumo': instance.idInsumo,
      'id_usuario': instance.idUsuario,
      'id_area': instance.idArea,
      'observaciones': instance.observaciones,
      'insumo_nombre': instance.insumoNombre,
      'area_nombre': instance.areaNombre,
      'usuario_nombre': instance.usuarioNombre,
    };

const _$TipoMovimientoEnumMap = {
  TipoMovimiento.entrada: 'entrada',
  TipoMovimiento.salida: 'salida',
  TipoMovimiento.ajuste: 'ajuste',
};
