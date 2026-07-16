// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'perfil.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PerfilImpl _$$PerfilImplFromJson(Map<String, dynamic> json) => _$PerfilImpl(
  id: json['id'] as String,
  tenantId: json['tenant_id'] as String,
  email: json['email'] as String,
  nombreCompleto: json['nombre_completo'] as String,
  rol: $enumDecode(_$RolUsuarioEnumMap, json['rol']),
  idArea: json['id_area'] as String?,
  activo: json['activo'] as bool,
  debeCambiarContrasena: json['debe_cambiar_contrasena'] as bool? ?? false,
);

Map<String, dynamic> _$$PerfilImplToJson(_$PerfilImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tenant_id': instance.tenantId,
      'email': instance.email,
      'nombre_completo': instance.nombreCompleto,
      'rol': _$RolUsuarioEnumMap[instance.rol]!,
      'id_area': instance.idArea,
      'activo': instance.activo,
      'debe_cambiar_contrasena': instance.debeCambiarContrasena,
    };

const _$RolUsuarioEnumMap = {
  RolUsuario.administrador: 'administrador',
  RolUsuario.empleado: 'empleado',
};
