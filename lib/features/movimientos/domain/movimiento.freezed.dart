// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'movimiento.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Movimiento _$MovimientoFromJson(Map<String, dynamic> json) {
  return _Movimiento.fromJson(json);
}

/// @nodoc
mixin _$Movimiento {
  String get id => throw _privateConstructorUsedError;
  TipoMovimiento get tipo => throw _privateConstructorUsedError;
  int get cantidad => throw _privateConstructorUsedError;
  @JsonKey(name: 'fecha_utc')
  DateTime get fechaUtc => throw _privateConstructorUsedError;
  @JsonKey(name: 'id_insumo')
  String get idInsumo => throw _privateConstructorUsedError;
  @JsonKey(name: 'id_usuario')
  String get idUsuario => throw _privateConstructorUsedError;
  @JsonKey(name: 'id_area')
  String get idArea => throw _privateConstructorUsedError;
  String? get observaciones =>
      throw _privateConstructorUsedError; // Nombres embebidos desde PostgREST (pueden faltar según el select)
  @JsonKey(name: 'insumos', fromJson: _nombre)
  String? get insumoNombre => throw _privateConstructorUsedError;
  @JsonKey(name: 'areas', fromJson: _nombre)
  String? get areaNombre => throw _privateConstructorUsedError;
  @JsonKey(name: 'perfiles', fromJson: _nombreCompleto)
  String? get usuarioNombre => throw _privateConstructorUsedError;

  /// Serializes this Movimiento to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Movimiento
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MovimientoCopyWith<Movimiento> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MovimientoCopyWith<$Res> {
  factory $MovimientoCopyWith(
    Movimiento value,
    $Res Function(Movimiento) then,
  ) = _$MovimientoCopyWithImpl<$Res, Movimiento>;
  @useResult
  $Res call({
    String id,
    TipoMovimiento tipo,
    int cantidad,
    @JsonKey(name: 'fecha_utc') DateTime fechaUtc,
    @JsonKey(name: 'id_insumo') String idInsumo,
    @JsonKey(name: 'id_usuario') String idUsuario,
    @JsonKey(name: 'id_area') String idArea,
    String? observaciones,
    @JsonKey(name: 'insumos', fromJson: _nombre) String? insumoNombre,
    @JsonKey(name: 'areas', fromJson: _nombre) String? areaNombre,
    @JsonKey(name: 'perfiles', fromJson: _nombreCompleto) String? usuarioNombre,
  });
}

/// @nodoc
class _$MovimientoCopyWithImpl<$Res, $Val extends Movimiento>
    implements $MovimientoCopyWith<$Res> {
  _$MovimientoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Movimiento
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? tipo = null,
    Object? cantidad = null,
    Object? fechaUtc = null,
    Object? idInsumo = null,
    Object? idUsuario = null,
    Object? idArea = null,
    Object? observaciones = freezed,
    Object? insumoNombre = freezed,
    Object? areaNombre = freezed,
    Object? usuarioNombre = freezed,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            tipo:
                null == tipo
                    ? _value.tipo
                    : tipo // ignore: cast_nullable_to_non_nullable
                        as TipoMovimiento,
            cantidad:
                null == cantidad
                    ? _value.cantidad
                    : cantidad // ignore: cast_nullable_to_non_nullable
                        as int,
            fechaUtc:
                null == fechaUtc
                    ? _value.fechaUtc
                    : fechaUtc // ignore: cast_nullable_to_non_nullable
                        as DateTime,
            idInsumo:
                null == idInsumo
                    ? _value.idInsumo
                    : idInsumo // ignore: cast_nullable_to_non_nullable
                        as String,
            idUsuario:
                null == idUsuario
                    ? _value.idUsuario
                    : idUsuario // ignore: cast_nullable_to_non_nullable
                        as String,
            idArea:
                null == idArea
                    ? _value.idArea
                    : idArea // ignore: cast_nullable_to_non_nullable
                        as String,
            observaciones:
                freezed == observaciones
                    ? _value.observaciones
                    : observaciones // ignore: cast_nullable_to_non_nullable
                        as String?,
            insumoNombre:
                freezed == insumoNombre
                    ? _value.insumoNombre
                    : insumoNombre // ignore: cast_nullable_to_non_nullable
                        as String?,
            areaNombre:
                freezed == areaNombre
                    ? _value.areaNombre
                    : areaNombre // ignore: cast_nullable_to_non_nullable
                        as String?,
            usuarioNombre:
                freezed == usuarioNombre
                    ? _value.usuarioNombre
                    : usuarioNombre // ignore: cast_nullable_to_non_nullable
                        as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MovimientoImplCopyWith<$Res>
    implements $MovimientoCopyWith<$Res> {
  factory _$$MovimientoImplCopyWith(
    _$MovimientoImpl value,
    $Res Function(_$MovimientoImpl) then,
  ) = __$$MovimientoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    TipoMovimiento tipo,
    int cantidad,
    @JsonKey(name: 'fecha_utc') DateTime fechaUtc,
    @JsonKey(name: 'id_insumo') String idInsumo,
    @JsonKey(name: 'id_usuario') String idUsuario,
    @JsonKey(name: 'id_area') String idArea,
    String? observaciones,
    @JsonKey(name: 'insumos', fromJson: _nombre) String? insumoNombre,
    @JsonKey(name: 'areas', fromJson: _nombre) String? areaNombre,
    @JsonKey(name: 'perfiles', fromJson: _nombreCompleto) String? usuarioNombre,
  });
}

/// @nodoc
class __$$MovimientoImplCopyWithImpl<$Res>
    extends _$MovimientoCopyWithImpl<$Res, _$MovimientoImpl>
    implements _$$MovimientoImplCopyWith<$Res> {
  __$$MovimientoImplCopyWithImpl(
    _$MovimientoImpl _value,
    $Res Function(_$MovimientoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Movimiento
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? tipo = null,
    Object? cantidad = null,
    Object? fechaUtc = null,
    Object? idInsumo = null,
    Object? idUsuario = null,
    Object? idArea = null,
    Object? observaciones = freezed,
    Object? insumoNombre = freezed,
    Object? areaNombre = freezed,
    Object? usuarioNombre = freezed,
  }) {
    return _then(
      _$MovimientoImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        tipo:
            null == tipo
                ? _value.tipo
                : tipo // ignore: cast_nullable_to_non_nullable
                    as TipoMovimiento,
        cantidad:
            null == cantidad
                ? _value.cantidad
                : cantidad // ignore: cast_nullable_to_non_nullable
                    as int,
        fechaUtc:
            null == fechaUtc
                ? _value.fechaUtc
                : fechaUtc // ignore: cast_nullable_to_non_nullable
                    as DateTime,
        idInsumo:
            null == idInsumo
                ? _value.idInsumo
                : idInsumo // ignore: cast_nullable_to_non_nullable
                    as String,
        idUsuario:
            null == idUsuario
                ? _value.idUsuario
                : idUsuario // ignore: cast_nullable_to_non_nullable
                    as String,
        idArea:
            null == idArea
                ? _value.idArea
                : idArea // ignore: cast_nullable_to_non_nullable
                    as String,
        observaciones:
            freezed == observaciones
                ? _value.observaciones
                : observaciones // ignore: cast_nullable_to_non_nullable
                    as String?,
        insumoNombre:
            freezed == insumoNombre
                ? _value.insumoNombre
                : insumoNombre // ignore: cast_nullable_to_non_nullable
                    as String?,
        areaNombre:
            freezed == areaNombre
                ? _value.areaNombre
                : areaNombre // ignore: cast_nullable_to_non_nullable
                    as String?,
        usuarioNombre:
            freezed == usuarioNombre
                ? _value.usuarioNombre
                : usuarioNombre // ignore: cast_nullable_to_non_nullable
                    as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MovimientoImpl implements _Movimiento {
  const _$MovimientoImpl({
    required this.id,
    required this.tipo,
    required this.cantidad,
    @JsonKey(name: 'fecha_utc') required this.fechaUtc,
    @JsonKey(name: 'id_insumo') required this.idInsumo,
    @JsonKey(name: 'id_usuario') required this.idUsuario,
    @JsonKey(name: 'id_area') required this.idArea,
    this.observaciones,
    @JsonKey(name: 'insumos', fromJson: _nombre) this.insumoNombre,
    @JsonKey(name: 'areas', fromJson: _nombre) this.areaNombre,
    @JsonKey(name: 'perfiles', fromJson: _nombreCompleto) this.usuarioNombre,
  });

  factory _$MovimientoImpl.fromJson(Map<String, dynamic> json) =>
      _$$MovimientoImplFromJson(json);

  @override
  final String id;
  @override
  final TipoMovimiento tipo;
  @override
  final int cantidad;
  @override
  @JsonKey(name: 'fecha_utc')
  final DateTime fechaUtc;
  @override
  @JsonKey(name: 'id_insumo')
  final String idInsumo;
  @override
  @JsonKey(name: 'id_usuario')
  final String idUsuario;
  @override
  @JsonKey(name: 'id_area')
  final String idArea;
  @override
  final String? observaciones;
  // Nombres embebidos desde PostgREST (pueden faltar según el select)
  @override
  @JsonKey(name: 'insumos', fromJson: _nombre)
  final String? insumoNombre;
  @override
  @JsonKey(name: 'areas', fromJson: _nombre)
  final String? areaNombre;
  @override
  @JsonKey(name: 'perfiles', fromJson: _nombreCompleto)
  final String? usuarioNombre;

  @override
  String toString() {
    return 'Movimiento(id: $id, tipo: $tipo, cantidad: $cantidad, fechaUtc: $fechaUtc, idInsumo: $idInsumo, idUsuario: $idUsuario, idArea: $idArea, observaciones: $observaciones, insumoNombre: $insumoNombre, areaNombre: $areaNombre, usuarioNombre: $usuarioNombre)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MovimientoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.tipo, tipo) || other.tipo == tipo) &&
            (identical(other.cantidad, cantidad) ||
                other.cantidad == cantidad) &&
            (identical(other.fechaUtc, fechaUtc) ||
                other.fechaUtc == fechaUtc) &&
            (identical(other.idInsumo, idInsumo) ||
                other.idInsumo == idInsumo) &&
            (identical(other.idUsuario, idUsuario) ||
                other.idUsuario == idUsuario) &&
            (identical(other.idArea, idArea) || other.idArea == idArea) &&
            (identical(other.observaciones, observaciones) ||
                other.observaciones == observaciones) &&
            (identical(other.insumoNombre, insumoNombre) ||
                other.insumoNombre == insumoNombre) &&
            (identical(other.areaNombre, areaNombre) ||
                other.areaNombre == areaNombre) &&
            (identical(other.usuarioNombre, usuarioNombre) ||
                other.usuarioNombre == usuarioNombre));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    tipo,
    cantidad,
    fechaUtc,
    idInsumo,
    idUsuario,
    idArea,
    observaciones,
    insumoNombre,
    areaNombre,
    usuarioNombre,
  );

  /// Create a copy of Movimiento
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MovimientoImplCopyWith<_$MovimientoImpl> get copyWith =>
      __$$MovimientoImplCopyWithImpl<_$MovimientoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MovimientoImplToJson(this);
  }
}

abstract class _Movimiento implements Movimiento {
  const factory _Movimiento({
    required final String id,
    required final TipoMovimiento tipo,
    required final int cantidad,
    @JsonKey(name: 'fecha_utc') required final DateTime fechaUtc,
    @JsonKey(name: 'id_insumo') required final String idInsumo,
    @JsonKey(name: 'id_usuario') required final String idUsuario,
    @JsonKey(name: 'id_area') required final String idArea,
    final String? observaciones,
    @JsonKey(name: 'insumos', fromJson: _nombre) final String? insumoNombre,
    @JsonKey(name: 'areas', fromJson: _nombre) final String? areaNombre,
    @JsonKey(name: 'perfiles', fromJson: _nombreCompleto)
    final String? usuarioNombre,
  }) = _$MovimientoImpl;

  factory _Movimiento.fromJson(Map<String, dynamic> json) =
      _$MovimientoImpl.fromJson;

  @override
  String get id;
  @override
  TipoMovimiento get tipo;
  @override
  int get cantidad;
  @override
  @JsonKey(name: 'fecha_utc')
  DateTime get fechaUtc;
  @override
  @JsonKey(name: 'id_insumo')
  String get idInsumo;
  @override
  @JsonKey(name: 'id_usuario')
  String get idUsuario;
  @override
  @JsonKey(name: 'id_area')
  String get idArea;
  @override
  String? get observaciones; // Nombres embebidos desde PostgREST (pueden faltar según el select)
  @override
  @JsonKey(name: 'insumos', fromJson: _nombre)
  String? get insumoNombre;
  @override
  @JsonKey(name: 'areas', fromJson: _nombre)
  String? get areaNombre;
  @override
  @JsonKey(name: 'perfiles', fromJson: _nombreCompleto)
  String? get usuarioNombre;

  /// Create a copy of Movimiento
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MovimientoImplCopyWith<_$MovimientoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
