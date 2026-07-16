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
      insumoNombre: _nombre(json['insumos']),
      areaNombre: _nombre(json['areas']),
      usuarioNombre: _nombreCompleto(json['perfiles']),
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
      'insumos': instance.insumoNombre,
      'areas': instance.areaNombre,
      'perfiles': instance.usuarioNombre,
    };

const _$TipoMovimientoEnumMap = {
  TipoMovimiento.entrada: 'entrada',
  TipoMovimiento.salida: 'salida',
  TipoMovimiento.ajuste: 'ajuste',
};
