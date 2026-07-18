// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'movimiento.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Movimiento {

 String get id; TipoMovimiento get tipo; int get cantidad;@JsonKey(name: 'fecha_utc') DateTime get fechaUtc;@JsonKey(name: 'id_insumo') String get idInsumo;@JsonKey(name: 'id_usuario') String get idUsuario;@JsonKey(name: 'id_area') String get idArea; String? get observaciones;// Nombres relacionados, aplanados por la capa de datos (pueden faltar).
@JsonKey(name: 'insumo_nombre') String? get insumoNombre;@JsonKey(name: 'area_nombre') String? get areaNombre;@JsonKey(name: 'usuario_nombre') String? get usuarioNombre;
/// Create a copy of Movimiento
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovimientoCopyWith<Movimiento> get copyWith => _$MovimientoCopyWithImpl<Movimiento>(this as Movimiento, _$identity);

  /// Serializes this Movimiento to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Movimiento&&(identical(other.id, id) || other.id == id)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.cantidad, cantidad) || other.cantidad == cantidad)&&(identical(other.fechaUtc, fechaUtc) || other.fechaUtc == fechaUtc)&&(identical(other.idInsumo, idInsumo) || other.idInsumo == idInsumo)&&(identical(other.idUsuario, idUsuario) || other.idUsuario == idUsuario)&&(identical(other.idArea, idArea) || other.idArea == idArea)&&(identical(other.observaciones, observaciones) || other.observaciones == observaciones)&&(identical(other.insumoNombre, insumoNombre) || other.insumoNombre == insumoNombre)&&(identical(other.areaNombre, areaNombre) || other.areaNombre == areaNombre)&&(identical(other.usuarioNombre, usuarioNombre) || other.usuarioNombre == usuarioNombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tipo,cantidad,fechaUtc,idInsumo,idUsuario,idArea,observaciones,insumoNombre,areaNombre,usuarioNombre);

@override
String toString() {
  return 'Movimiento(id: $id, tipo: $tipo, cantidad: $cantidad, fechaUtc: $fechaUtc, idInsumo: $idInsumo, idUsuario: $idUsuario, idArea: $idArea, observaciones: $observaciones, insumoNombre: $insumoNombre, areaNombre: $areaNombre, usuarioNombre: $usuarioNombre)';
}


}

/// @nodoc
abstract mixin class $MovimientoCopyWith<$Res>  {
  factory $MovimientoCopyWith(Movimiento value, $Res Function(Movimiento) _then) = _$MovimientoCopyWithImpl;
@useResult
$Res call({
 String id, TipoMovimiento tipo, int cantidad,@JsonKey(name: 'fecha_utc') DateTime fechaUtc,@JsonKey(name: 'id_insumo') String idInsumo,@JsonKey(name: 'id_usuario') String idUsuario,@JsonKey(name: 'id_area') String idArea, String? observaciones,@JsonKey(name: 'insumo_nombre') String? insumoNombre,@JsonKey(name: 'area_nombre') String? areaNombre,@JsonKey(name: 'usuario_nombre') String? usuarioNombre
});




}
/// @nodoc
class _$MovimientoCopyWithImpl<$Res>
    implements $MovimientoCopyWith<$Res> {
  _$MovimientoCopyWithImpl(this._self, this._then);

  final Movimiento _self;
  final $Res Function(Movimiento) _then;

/// Create a copy of Movimiento
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tipo = null,Object? cantidad = null,Object? fechaUtc = null,Object? idInsumo = null,Object? idUsuario = null,Object? idArea = null,Object? observaciones = freezed,Object? insumoNombre = freezed,Object? areaNombre = freezed,Object? usuarioNombre = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoMovimiento,cantidad: null == cantidad ? _self.cantidad : cantidad // ignore: cast_nullable_to_non_nullable
as int,fechaUtc: null == fechaUtc ? _self.fechaUtc : fechaUtc // ignore: cast_nullable_to_non_nullable
as DateTime,idInsumo: null == idInsumo ? _self.idInsumo : idInsumo // ignore: cast_nullable_to_non_nullable
as String,idUsuario: null == idUsuario ? _self.idUsuario : idUsuario // ignore: cast_nullable_to_non_nullable
as String,idArea: null == idArea ? _self.idArea : idArea // ignore: cast_nullable_to_non_nullable
as String,observaciones: freezed == observaciones ? _self.observaciones : observaciones // ignore: cast_nullable_to_non_nullable
as String?,insumoNombre: freezed == insumoNombre ? _self.insumoNombre : insumoNombre // ignore: cast_nullable_to_non_nullable
as String?,areaNombre: freezed == areaNombre ? _self.areaNombre : areaNombre // ignore: cast_nullable_to_non_nullable
as String?,usuarioNombre: freezed == usuarioNombre ? _self.usuarioNombre : usuarioNombre // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Movimiento].
extension MovimientoPatterns on Movimiento {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Movimiento value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Movimiento() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Movimiento value)  $default,){
final _that = this;
switch (_that) {
case _Movimiento():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Movimiento value)?  $default,){
final _that = this;
switch (_that) {
case _Movimiento() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TipoMovimiento tipo,  int cantidad, @JsonKey(name: 'fecha_utc')  DateTime fechaUtc, @JsonKey(name: 'id_insumo')  String idInsumo, @JsonKey(name: 'id_usuario')  String idUsuario, @JsonKey(name: 'id_area')  String idArea,  String? observaciones, @JsonKey(name: 'insumo_nombre')  String? insumoNombre, @JsonKey(name: 'area_nombre')  String? areaNombre, @JsonKey(name: 'usuario_nombre')  String? usuarioNombre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Movimiento() when $default != null:
return $default(_that.id,_that.tipo,_that.cantidad,_that.fechaUtc,_that.idInsumo,_that.idUsuario,_that.idArea,_that.observaciones,_that.insumoNombre,_that.areaNombre,_that.usuarioNombre);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TipoMovimiento tipo,  int cantidad, @JsonKey(name: 'fecha_utc')  DateTime fechaUtc, @JsonKey(name: 'id_insumo')  String idInsumo, @JsonKey(name: 'id_usuario')  String idUsuario, @JsonKey(name: 'id_area')  String idArea,  String? observaciones, @JsonKey(name: 'insumo_nombre')  String? insumoNombre, @JsonKey(name: 'area_nombre')  String? areaNombre, @JsonKey(name: 'usuario_nombre')  String? usuarioNombre)  $default,) {final _that = this;
switch (_that) {
case _Movimiento():
return $default(_that.id,_that.tipo,_that.cantidad,_that.fechaUtc,_that.idInsumo,_that.idUsuario,_that.idArea,_that.observaciones,_that.insumoNombre,_that.areaNombre,_that.usuarioNombre);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TipoMovimiento tipo,  int cantidad, @JsonKey(name: 'fecha_utc')  DateTime fechaUtc, @JsonKey(name: 'id_insumo')  String idInsumo, @JsonKey(name: 'id_usuario')  String idUsuario, @JsonKey(name: 'id_area')  String idArea,  String? observaciones, @JsonKey(name: 'insumo_nombre')  String? insumoNombre, @JsonKey(name: 'area_nombre')  String? areaNombre, @JsonKey(name: 'usuario_nombre')  String? usuarioNombre)?  $default,) {final _that = this;
switch (_that) {
case _Movimiento() when $default != null:
return $default(_that.id,_that.tipo,_that.cantidad,_that.fechaUtc,_that.idInsumo,_that.idUsuario,_that.idArea,_that.observaciones,_that.insumoNombre,_that.areaNombre,_that.usuarioNombre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Movimiento implements Movimiento {
  const _Movimiento({required this.id, required this.tipo, required this.cantidad, @JsonKey(name: 'fecha_utc') required this.fechaUtc, @JsonKey(name: 'id_insumo') required this.idInsumo, @JsonKey(name: 'id_usuario') required this.idUsuario, @JsonKey(name: 'id_area') required this.idArea, this.observaciones, @JsonKey(name: 'insumo_nombre') this.insumoNombre, @JsonKey(name: 'area_nombre') this.areaNombre, @JsonKey(name: 'usuario_nombre') this.usuarioNombre});
  factory _Movimiento.fromJson(Map<String, dynamic> json) => _$MovimientoFromJson(json);

@override final  String id;
@override final  TipoMovimiento tipo;
@override final  int cantidad;
@override@JsonKey(name: 'fecha_utc') final  DateTime fechaUtc;
@override@JsonKey(name: 'id_insumo') final  String idInsumo;
@override@JsonKey(name: 'id_usuario') final  String idUsuario;
@override@JsonKey(name: 'id_area') final  String idArea;
@override final  String? observaciones;
// Nombres relacionados, aplanados por la capa de datos (pueden faltar).
@override@JsonKey(name: 'insumo_nombre') final  String? insumoNombre;
@override@JsonKey(name: 'area_nombre') final  String? areaNombre;
@override@JsonKey(name: 'usuario_nombre') final  String? usuarioNombre;

/// Create a copy of Movimiento
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovimientoCopyWith<_Movimiento> get copyWith => __$MovimientoCopyWithImpl<_Movimiento>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MovimientoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Movimiento&&(identical(other.id, id) || other.id == id)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.cantidad, cantidad) || other.cantidad == cantidad)&&(identical(other.fechaUtc, fechaUtc) || other.fechaUtc == fechaUtc)&&(identical(other.idInsumo, idInsumo) || other.idInsumo == idInsumo)&&(identical(other.idUsuario, idUsuario) || other.idUsuario == idUsuario)&&(identical(other.idArea, idArea) || other.idArea == idArea)&&(identical(other.observaciones, observaciones) || other.observaciones == observaciones)&&(identical(other.insumoNombre, insumoNombre) || other.insumoNombre == insumoNombre)&&(identical(other.areaNombre, areaNombre) || other.areaNombre == areaNombre)&&(identical(other.usuarioNombre, usuarioNombre) || other.usuarioNombre == usuarioNombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tipo,cantidad,fechaUtc,idInsumo,idUsuario,idArea,observaciones,insumoNombre,areaNombre,usuarioNombre);

@override
String toString() {
  return 'Movimiento(id: $id, tipo: $tipo, cantidad: $cantidad, fechaUtc: $fechaUtc, idInsumo: $idInsumo, idUsuario: $idUsuario, idArea: $idArea, observaciones: $observaciones, insumoNombre: $insumoNombre, areaNombre: $areaNombre, usuarioNombre: $usuarioNombre)';
}


}

/// @nodoc
abstract mixin class _$MovimientoCopyWith<$Res> implements $MovimientoCopyWith<$Res> {
  factory _$MovimientoCopyWith(_Movimiento value, $Res Function(_Movimiento) _then) = __$MovimientoCopyWithImpl;
@override @useResult
$Res call({
 String id, TipoMovimiento tipo, int cantidad,@JsonKey(name: 'fecha_utc') DateTime fechaUtc,@JsonKey(name: 'id_insumo') String idInsumo,@JsonKey(name: 'id_usuario') String idUsuario,@JsonKey(name: 'id_area') String idArea, String? observaciones,@JsonKey(name: 'insumo_nombre') String? insumoNombre,@JsonKey(name: 'area_nombre') String? areaNombre,@JsonKey(name: 'usuario_nombre') String? usuarioNombre
});




}
/// @nodoc
class __$MovimientoCopyWithImpl<$Res>
    implements _$MovimientoCopyWith<$Res> {
  __$MovimientoCopyWithImpl(this._self, this._then);

  final _Movimiento _self;
  final $Res Function(_Movimiento) _then;

/// Create a copy of Movimiento
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tipo = null,Object? cantidad = null,Object? fechaUtc = null,Object? idInsumo = null,Object? idUsuario = null,Object? idArea = null,Object? observaciones = freezed,Object? insumoNombre = freezed,Object? areaNombre = freezed,Object? usuarioNombre = freezed,}) {
  return _then(_Movimiento(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as TipoMovimiento,cantidad: null == cantidad ? _self.cantidad : cantidad // ignore: cast_nullable_to_non_nullable
as int,fechaUtc: null == fechaUtc ? _self.fechaUtc : fechaUtc // ignore: cast_nullable_to_non_nullable
as DateTime,idInsumo: null == idInsumo ? _self.idInsumo : idInsumo // ignore: cast_nullable_to_non_nullable
as String,idUsuario: null == idUsuario ? _self.idUsuario : idUsuario // ignore: cast_nullable_to_non_nullable
as String,idArea: null == idArea ? _self.idArea : idArea // ignore: cast_nullable_to_non_nullable
as String,observaciones: freezed == observaciones ? _self.observaciones : observaciones // ignore: cast_nullable_to_non_nullable
as String?,insumoNombre: freezed == insumoNombre ? _self.insumoNombre : insumoNombre // ignore: cast_nullable_to_non_nullable
as String?,areaNombre: freezed == areaNombre ? _self.areaNombre : areaNombre // ignore: cast_nullable_to_non_nullable
as String?,usuarioNombre: freezed == usuarioNombre ? _self.usuarioNombre : usuarioNombre // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
