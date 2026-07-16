// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'perfil.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Perfil _$PerfilFromJson(Map<String, dynamic> json) {
  return _Perfil.fromJson(json);
}

/// @nodoc
mixin _$Perfil {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'tenant_id')
  String get tenantId => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  @JsonKey(name: 'nombre_completo')
  String get nombreCompleto => throw _privateConstructorUsedError;
  RolUsuario get rol => throw _privateConstructorUsedError;
  @JsonKey(name: 'id_area')
  String? get idArea => throw _privateConstructorUsedError;
  bool get activo => throw _privateConstructorUsedError;
  @JsonKey(name: 'debe_cambiar_contrasena')
  bool get debeCambiarContrasena => throw _privateConstructorUsedError;

  /// Serializes this Perfil to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Perfil
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PerfilCopyWith<Perfil> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PerfilCopyWith<$Res> {
  factory $PerfilCopyWith(Perfil value, $Res Function(Perfil) then) =
      _$PerfilCopyWithImpl<$Res, Perfil>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'tenant_id') String tenantId,
    String email,
    @JsonKey(name: 'nombre_completo') String nombreCompleto,
    RolUsuario rol,
    @JsonKey(name: 'id_area') String? idArea,
    bool activo,
    @JsonKey(name: 'debe_cambiar_contrasena') bool debeCambiarContrasena,
  });
}

/// @nodoc
class _$PerfilCopyWithImpl<$Res, $Val extends Perfil>
    implements $PerfilCopyWith<$Res> {
  _$PerfilCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Perfil
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? tenantId = null,
    Object? email = null,
    Object? nombreCompleto = null,
    Object? rol = null,
    Object? idArea = freezed,
    Object? activo = null,
    Object? debeCambiarContrasena = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            tenantId:
                null == tenantId
                    ? _value.tenantId
                    : tenantId // ignore: cast_nullable_to_non_nullable
                        as String,
            email:
                null == email
                    ? _value.email
                    : email // ignore: cast_nullable_to_non_nullable
                        as String,
            nombreCompleto:
                null == nombreCompleto
                    ? _value.nombreCompleto
                    : nombreCompleto // ignore: cast_nullable_to_non_nullable
                        as String,
            rol:
                null == rol
                    ? _value.rol
                    : rol // ignore: cast_nullable_to_non_nullable
                        as RolUsuario,
            idArea:
                freezed == idArea
                    ? _value.idArea
                    : idArea // ignore: cast_nullable_to_non_nullable
                        as String?,
            activo:
                null == activo
                    ? _value.activo
                    : activo // ignore: cast_nullable_to_non_nullable
                        as bool,
            debeCambiarContrasena:
                null == debeCambiarContrasena
                    ? _value.debeCambiarContrasena
                    : debeCambiarContrasena // ignore: cast_nullable_to_non_nullable
                        as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PerfilImplCopyWith<$Res> implements $PerfilCopyWith<$Res> {
  factory _$$PerfilImplCopyWith(
    _$PerfilImpl value,
    $Res Function(_$PerfilImpl) then,
  ) = __$$PerfilImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'tenant_id') String tenantId,
    String email,
    @JsonKey(name: 'nombre_completo') String nombreCompleto,
    RolUsuario rol,
    @JsonKey(name: 'id_area') String? idArea,
    bool activo,
    @JsonKey(name: 'debe_cambiar_contrasena') bool debeCambiarContrasena,
  });
}

/// @nodoc
class __$$PerfilImplCopyWithImpl<$Res>
    extends _$PerfilCopyWithImpl<$Res, _$PerfilImpl>
    implements _$$PerfilImplCopyWith<$Res> {
  __$$PerfilImplCopyWithImpl(
    _$PerfilImpl _value,
    $Res Function(_$PerfilImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Perfil
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? tenantId = null,
    Object? email = null,
    Object? nombreCompleto = null,
    Object? rol = null,
    Object? idArea = freezed,
    Object? activo = null,
    Object? debeCambiarContrasena = null,
  }) {
    return _then(
      _$PerfilImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        tenantId:
            null == tenantId
                ? _value.tenantId
                : tenantId // ignore: cast_nullable_to_non_nullable
                    as String,
        email:
            null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                    as String,
        nombreCompleto:
            null == nombreCompleto
                ? _value.nombreCompleto
                : nombreCompleto // ignore: cast_nullable_to_non_nullable
                    as String,
        rol:
            null == rol
                ? _value.rol
                : rol // ignore: cast_nullable_to_non_nullable
                    as RolUsuario,
        idArea:
            freezed == idArea
                ? _value.idArea
                : idArea // ignore: cast_nullable_to_non_nullable
                    as String?,
        activo:
            null == activo
                ? _value.activo
                : activo // ignore: cast_nullable_to_non_nullable
                    as bool,
        debeCambiarContrasena:
            null == debeCambiarContrasena
                ? _value.debeCambiarContrasena
                : debeCambiarContrasena // ignore: cast_nullable_to_non_nullable
                    as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PerfilImpl extends _Perfil {
  const _$PerfilImpl({
    required this.id,
    @JsonKey(name: 'tenant_id') required this.tenantId,
    required this.email,
    @JsonKey(name: 'nombre_completo') required this.nombreCompleto,
    required this.rol,
    @JsonKey(name: 'id_area') this.idArea,
    required this.activo,
    @JsonKey(name: 'debe_cambiar_contrasena')
    this.debeCambiarContrasena = false,
  }) : super._();

  factory _$PerfilImpl.fromJson(Map<String, dynamic> json) =>
      _$$PerfilImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'tenant_id')
  final String tenantId;
  @override
  final String email;
  @override
  @JsonKey(name: 'nombre_completo')
  final String nombreCompleto;
  @override
  final RolUsuario rol;
  @override
  @JsonKey(name: 'id_area')
  final String? idArea;
  @override
  final bool activo;
  @override
  @JsonKey(name: 'debe_cambiar_contrasena')
  final bool debeCambiarContrasena;

  @override
  String toString() {
    return 'Perfil(id: $id, tenantId: $tenantId, email: $email, nombreCompleto: $nombreCompleto, rol: $rol, idArea: $idArea, activo: $activo, debeCambiarContrasena: $debeCambiarContrasena)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PerfilImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.tenantId, tenantId) ||
                other.tenantId == tenantId) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.nombreCompleto, nombreCompleto) ||
                other.nombreCompleto == nombreCompleto) &&
            (identical(other.rol, rol) || other.rol == rol) &&
            (identical(other.idArea, idArea) || other.idArea == idArea) &&
            (identical(other.activo, activo) || other.activo == activo) &&
            (identical(other.debeCambiarContrasena, debeCambiarContrasena) ||
                other.debeCambiarContrasena == debeCambiarContrasena));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    tenantId,
    email,
    nombreCompleto,
    rol,
    idArea,
    activo,
    debeCambiarContrasena,
  );

  /// Create a copy of Perfil
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PerfilImplCopyWith<_$PerfilImpl> get copyWith =>
      __$$PerfilImplCopyWithImpl<_$PerfilImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PerfilImplToJson(this);
  }
}

abstract class _Perfil extends Perfil {
  const factory _Perfil({
    required final String id,
    @JsonKey(name: 'tenant_id') required final String tenantId,
    required final String email,
    @JsonKey(name: 'nombre_completo') required final String nombreCompleto,
    required final RolUsuario rol,
    @JsonKey(name: 'id_area') final String? idArea,
    required final bool activo,
    @JsonKey(name: 'debe_cambiar_contrasena') final bool debeCambiarContrasena,
  }) = _$PerfilImpl;
  const _Perfil._() : super._();

  factory _Perfil.fromJson(Map<String, dynamic> json) = _$PerfilImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'tenant_id')
  String get tenantId;
  @override
  String get email;
  @override
  @JsonKey(name: 'nombre_completo')
  String get nombreCompleto;
  @override
  RolUsuario get rol;
  @override
  @JsonKey(name: 'id_area')
  String? get idArea;
  @override
  bool get activo;
  @override
  @JsonKey(name: 'debe_cambiar_contrasena')
  bool get debeCambiarContrasena;

  /// Create a copy of Perfil
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PerfilImplCopyWith<_$PerfilImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
