// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'perfil.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Perfil {

 String get id;@JsonKey(name: 'id_tenant') String get tenantId; String get email;@JsonKey(name: 'nombre_completo') String get nombreCompleto; RolUsuario get rol;@JsonKey(name: 'id_area') String? get idArea; bool get activo;@JsonKey(name: 'debe_cambiar_contrasena') bool get debeCambiarContrasena;
/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PerfilCopyWith<Perfil> get copyWith => _$PerfilCopyWithImpl<Perfil>(this as Perfil, _$identity);

  /// Serializes this Perfil to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Perfil&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.email, email) || other.email == email)&&(identical(other.nombreCompleto, nombreCompleto) || other.nombreCompleto == nombreCompleto)&&(identical(other.rol, rol) || other.rol == rol)&&(identical(other.idArea, idArea) || other.idArea == idArea)&&(identical(other.activo, activo) || other.activo == activo)&&(identical(other.debeCambiarContrasena, debeCambiarContrasena) || other.debeCambiarContrasena == debeCambiarContrasena));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tenantId,email,nombreCompleto,rol,idArea,activo,debeCambiarContrasena);

@override
String toString() {
  return 'Perfil(id: $id, tenantId: $tenantId, email: $email, nombreCompleto: $nombreCompleto, rol: $rol, idArea: $idArea, activo: $activo, debeCambiarContrasena: $debeCambiarContrasena)';
}


}

/// @nodoc
abstract mixin class $PerfilCopyWith<$Res>  {
  factory $PerfilCopyWith(Perfil value, $Res Function(Perfil) _then) = _$PerfilCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'id_tenant') String tenantId, String email,@JsonKey(name: 'nombre_completo') String nombreCompleto, RolUsuario rol,@JsonKey(name: 'id_area') String? idArea, bool activo,@JsonKey(name: 'debe_cambiar_contrasena') bool debeCambiarContrasena
});




}
/// @nodoc
class _$PerfilCopyWithImpl<$Res>
    implements $PerfilCopyWith<$Res> {
  _$PerfilCopyWithImpl(this._self, this._then);

  final Perfil _self;
  final $Res Function(Perfil) _then;

/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tenantId = null,Object? email = null,Object? nombreCompleto = null,Object? rol = null,Object? idArea = freezed,Object? activo = null,Object? debeCambiarContrasena = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,nombreCompleto: null == nombreCompleto ? _self.nombreCompleto : nombreCompleto // ignore: cast_nullable_to_non_nullable
as String,rol: null == rol ? _self.rol : rol // ignore: cast_nullable_to_non_nullable
as RolUsuario,idArea: freezed == idArea ? _self.idArea : idArea // ignore: cast_nullable_to_non_nullable
as String?,activo: null == activo ? _self.activo : activo // ignore: cast_nullable_to_non_nullable
as bool,debeCambiarContrasena: null == debeCambiarContrasena ? _self.debeCambiarContrasena : debeCambiarContrasena // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Perfil].
extension PerfilPatterns on Perfil {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Perfil value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Perfil() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Perfil value)  $default,){
final _that = this;
switch (_that) {
case _Perfil():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Perfil value)?  $default,){
final _that = this;
switch (_that) {
case _Perfil() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'id_tenant')  String tenantId,  String email, @JsonKey(name: 'nombre_completo')  String nombreCompleto,  RolUsuario rol, @JsonKey(name: 'id_area')  String? idArea,  bool activo, @JsonKey(name: 'debe_cambiar_contrasena')  bool debeCambiarContrasena)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Perfil() when $default != null:
return $default(_that.id,_that.tenantId,_that.email,_that.nombreCompleto,_that.rol,_that.idArea,_that.activo,_that.debeCambiarContrasena);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'id_tenant')  String tenantId,  String email, @JsonKey(name: 'nombre_completo')  String nombreCompleto,  RolUsuario rol, @JsonKey(name: 'id_area')  String? idArea,  bool activo, @JsonKey(name: 'debe_cambiar_contrasena')  bool debeCambiarContrasena)  $default,) {final _that = this;
switch (_that) {
case _Perfil():
return $default(_that.id,_that.tenantId,_that.email,_that.nombreCompleto,_that.rol,_that.idArea,_that.activo,_that.debeCambiarContrasena);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'id_tenant')  String tenantId,  String email, @JsonKey(name: 'nombre_completo')  String nombreCompleto,  RolUsuario rol, @JsonKey(name: 'id_area')  String? idArea,  bool activo, @JsonKey(name: 'debe_cambiar_contrasena')  bool debeCambiarContrasena)?  $default,) {final _that = this;
switch (_that) {
case _Perfil() when $default != null:
return $default(_that.id,_that.tenantId,_that.email,_that.nombreCompleto,_that.rol,_that.idArea,_that.activo,_that.debeCambiarContrasena);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Perfil extends Perfil {
  const _Perfil({required this.id, @JsonKey(name: 'id_tenant') required this.tenantId, required this.email, @JsonKey(name: 'nombre_completo') required this.nombreCompleto, required this.rol, @JsonKey(name: 'id_area') this.idArea, required this.activo, @JsonKey(name: 'debe_cambiar_contrasena') this.debeCambiarContrasena = false}): super._();
  factory _Perfil.fromJson(Map<String, dynamic> json) => _$PerfilFromJson(json);

@override final  String id;
@override@JsonKey(name: 'id_tenant') final  String tenantId;
@override final  String email;
@override@JsonKey(name: 'nombre_completo') final  String nombreCompleto;
@override final  RolUsuario rol;
@override@JsonKey(name: 'id_area') final  String? idArea;
@override final  bool activo;
@override@JsonKey(name: 'debe_cambiar_contrasena') final  bool debeCambiarContrasena;

/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PerfilCopyWith<_Perfil> get copyWith => __$PerfilCopyWithImpl<_Perfil>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PerfilToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Perfil&&(identical(other.id, id) || other.id == id)&&(identical(other.tenantId, tenantId) || other.tenantId == tenantId)&&(identical(other.email, email) || other.email == email)&&(identical(other.nombreCompleto, nombreCompleto) || other.nombreCompleto == nombreCompleto)&&(identical(other.rol, rol) || other.rol == rol)&&(identical(other.idArea, idArea) || other.idArea == idArea)&&(identical(other.activo, activo) || other.activo == activo)&&(identical(other.debeCambiarContrasena, debeCambiarContrasena) || other.debeCambiarContrasena == debeCambiarContrasena));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tenantId,email,nombreCompleto,rol,idArea,activo,debeCambiarContrasena);

@override
String toString() {
  return 'Perfil(id: $id, tenantId: $tenantId, email: $email, nombreCompleto: $nombreCompleto, rol: $rol, idArea: $idArea, activo: $activo, debeCambiarContrasena: $debeCambiarContrasena)';
}


}

/// @nodoc
abstract mixin class _$PerfilCopyWith<$Res> implements $PerfilCopyWith<$Res> {
  factory _$PerfilCopyWith(_Perfil value, $Res Function(_Perfil) _then) = __$PerfilCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'id_tenant') String tenantId, String email,@JsonKey(name: 'nombre_completo') String nombreCompleto, RolUsuario rol,@JsonKey(name: 'id_area') String? idArea, bool activo,@JsonKey(name: 'debe_cambiar_contrasena') bool debeCambiarContrasena
});




}
/// @nodoc
class __$PerfilCopyWithImpl<$Res>
    implements _$PerfilCopyWith<$Res> {
  __$PerfilCopyWithImpl(this._self, this._then);

  final _Perfil _self;
  final $Res Function(_Perfil) _then;

/// Create a copy of Perfil
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tenantId = null,Object? email = null,Object? nombreCompleto = null,Object? rol = null,Object? idArea = freezed,Object? activo = null,Object? debeCambiarContrasena = null,}) {
  return _then(_Perfil(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tenantId: null == tenantId ? _self.tenantId : tenantId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,nombreCompleto: null == nombreCompleto ? _self.nombreCompleto : nombreCompleto // ignore: cast_nullable_to_non_nullable
as String,rol: null == rol ? _self.rol : rol // ignore: cast_nullable_to_non_nullable
as RolUsuario,idArea: freezed == idArea ? _self.idArea : idArea // ignore: cast_nullable_to_non_nullable
as String?,activo: null == activo ? _self.activo : activo // ignore: cast_nullable_to_non_nullable
as bool,debeCambiarContrasena: null == debeCambiarContrasena ? _self.debeCambiarContrasena : debeCambiarContrasena // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
