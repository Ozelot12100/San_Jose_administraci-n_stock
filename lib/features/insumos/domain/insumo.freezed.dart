// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'insumo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Insumo _$InsumoFromJson(Map<String, dynamic> json) {
  return _Insumo.fromJson(json);
}

/// @nodoc
mixin _$Insumo {
  String get id => throw _privateConstructorUsedError;
  String get nombre => throw _privateConstructorUsedError;
  String? get descripcion => throw _privateConstructorUsedError;
  String? get unidad => throw _privateConstructorUsedError;
  int get stock => throw _privateConstructorUsedError;
  @JsonKey(name: 'stock_minimo')
  int get stockMinimo => throw _privateConstructorUsedError;
  @JsonKey(name: 'id_proveedor')
  String? get idProveedor => throw _privateConstructorUsedError; // Nombre embebido desde PostgREST: proveedores(nombre)
  @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
  String? get proveedorNombre => throw _privateConstructorUsedError;
  bool get activo => throw _privateConstructorUsedError;

  /// Serializes this Insumo to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Insumo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $InsumoCopyWith<Insumo> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $InsumoCopyWith<$Res> {
  factory $InsumoCopyWith(Insumo value, $Res Function(Insumo) then) =
      _$InsumoCopyWithImpl<$Res, Insumo>;
  @useResult
  $Res call({
    String id,
    String nombre,
    String? descripcion,
    String? unidad,
    int stock,
    @JsonKey(name: 'stock_minimo') int stockMinimo,
    @JsonKey(name: 'id_proveedor') String? idProveedor,
    @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
    String? proveedorNombre,
    bool activo,
  });
}

/// @nodoc
class _$InsumoCopyWithImpl<$Res, $Val extends Insumo>
    implements $InsumoCopyWith<$Res> {
  _$InsumoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Insumo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? nombre = null,
    Object? descripcion = freezed,
    Object? unidad = freezed,
    Object? stock = null,
    Object? stockMinimo = null,
    Object? idProveedor = freezed,
    Object? proveedorNombre = freezed,
    Object? activo = null,
  }) {
    return _then(
      _value.copyWith(
            id:
                null == id
                    ? _value.id
                    : id // ignore: cast_nullable_to_non_nullable
                        as String,
            nombre:
                null == nombre
                    ? _value.nombre
                    : nombre // ignore: cast_nullable_to_non_nullable
                        as String,
            descripcion:
                freezed == descripcion
                    ? _value.descripcion
                    : descripcion // ignore: cast_nullable_to_non_nullable
                        as String?,
            unidad:
                freezed == unidad
                    ? _value.unidad
                    : unidad // ignore: cast_nullable_to_non_nullable
                        as String?,
            stock:
                null == stock
                    ? _value.stock
                    : stock // ignore: cast_nullable_to_non_nullable
                        as int,
            stockMinimo:
                null == stockMinimo
                    ? _value.stockMinimo
                    : stockMinimo // ignore: cast_nullable_to_non_nullable
                        as int,
            idProveedor:
                freezed == idProveedor
                    ? _value.idProveedor
                    : idProveedor // ignore: cast_nullable_to_non_nullable
                        as String?,
            proveedorNombre:
                freezed == proveedorNombre
                    ? _value.proveedorNombre
                    : proveedorNombre // ignore: cast_nullable_to_non_nullable
                        as String?,
            activo:
                null == activo
                    ? _value.activo
                    : activo // ignore: cast_nullable_to_non_nullable
                        as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$InsumoImplCopyWith<$Res> implements $InsumoCopyWith<$Res> {
  factory _$$InsumoImplCopyWith(
    _$InsumoImpl value,
    $Res Function(_$InsumoImpl) then,
  ) = __$$InsumoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String nombre,
    String? descripcion,
    String? unidad,
    int stock,
    @JsonKey(name: 'stock_minimo') int stockMinimo,
    @JsonKey(name: 'id_proveedor') String? idProveedor,
    @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
    String? proveedorNombre,
    bool activo,
  });
}

/// @nodoc
class __$$InsumoImplCopyWithImpl<$Res>
    extends _$InsumoCopyWithImpl<$Res, _$InsumoImpl>
    implements _$$InsumoImplCopyWith<$Res> {
  __$$InsumoImplCopyWithImpl(
    _$InsumoImpl _value,
    $Res Function(_$InsumoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Insumo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? nombre = null,
    Object? descripcion = freezed,
    Object? unidad = freezed,
    Object? stock = null,
    Object? stockMinimo = null,
    Object? idProveedor = freezed,
    Object? proveedorNombre = freezed,
    Object? activo = null,
  }) {
    return _then(
      _$InsumoImpl(
        id:
            null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                    as String,
        nombre:
            null == nombre
                ? _value.nombre
                : nombre // ignore: cast_nullable_to_non_nullable
                    as String,
        descripcion:
            freezed == descripcion
                ? _value.descripcion
                : descripcion // ignore: cast_nullable_to_non_nullable
                    as String?,
        unidad:
            freezed == unidad
                ? _value.unidad
                : unidad // ignore: cast_nullable_to_non_nullable
                    as String?,
        stock:
            null == stock
                ? _value.stock
                : stock // ignore: cast_nullable_to_non_nullable
                    as int,
        stockMinimo:
            null == stockMinimo
                ? _value.stockMinimo
                : stockMinimo // ignore: cast_nullable_to_non_nullable
                    as int,
        idProveedor:
            freezed == idProveedor
                ? _value.idProveedor
                : idProveedor // ignore: cast_nullable_to_non_nullable
                    as String?,
        proveedorNombre:
            freezed == proveedorNombre
                ? _value.proveedorNombre
                : proveedorNombre // ignore: cast_nullable_to_non_nullable
                    as String?,
        activo:
            null == activo
                ? _value.activo
                : activo // ignore: cast_nullable_to_non_nullable
                    as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$InsumoImpl extends _Insumo {
  const _$InsumoImpl({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.unidad,
    required this.stock,
    @JsonKey(name: 'stock_minimo') required this.stockMinimo,
    @JsonKey(name: 'id_proveedor') this.idProveedor,
    @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
    this.proveedorNombre,
    required this.activo,
  }) : super._();

  factory _$InsumoImpl.fromJson(Map<String, dynamic> json) =>
      _$$InsumoImplFromJson(json);

  @override
  final String id;
  @override
  final String nombre;
  @override
  final String? descripcion;
  @override
  final String? unidad;
  @override
  final int stock;
  @override
  @JsonKey(name: 'stock_minimo')
  final int stockMinimo;
  @override
  @JsonKey(name: 'id_proveedor')
  final String? idProveedor;
  // Nombre embebido desde PostgREST: proveedores(nombre)
  @override
  @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
  final String? proveedorNombre;
  @override
  final bool activo;

  @override
  String toString() {
    return 'Insumo(id: $id, nombre: $nombre, descripcion: $descripcion, unidad: $unidad, stock: $stock, stockMinimo: $stockMinimo, idProveedor: $idProveedor, proveedorNombre: $proveedorNombre, activo: $activo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InsumoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.nombre, nombre) || other.nombre == nombre) &&
            (identical(other.descripcion, descripcion) ||
                other.descripcion == descripcion) &&
            (identical(other.unidad, unidad) || other.unidad == unidad) &&
            (identical(other.stock, stock) || other.stock == stock) &&
            (identical(other.stockMinimo, stockMinimo) ||
                other.stockMinimo == stockMinimo) &&
            (identical(other.idProveedor, idProveedor) ||
                other.idProveedor == idProveedor) &&
            (identical(other.proveedorNombre, proveedorNombre) ||
                other.proveedorNombre == proveedorNombre) &&
            (identical(other.activo, activo) || other.activo == activo));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    nombre,
    descripcion,
    unidad,
    stock,
    stockMinimo,
    idProveedor,
    proveedorNombre,
    activo,
  );

  /// Create a copy of Insumo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InsumoImplCopyWith<_$InsumoImpl> get copyWith =>
      __$$InsumoImplCopyWithImpl<_$InsumoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$InsumoImplToJson(this);
  }
}

abstract class _Insumo extends Insumo {
  const factory _Insumo({
    required final String id,
    required final String nombre,
    final String? descripcion,
    final String? unidad,
    required final int stock,
    @JsonKey(name: 'stock_minimo') required final int stockMinimo,
    @JsonKey(name: 'id_proveedor') final String? idProveedor,
    @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
    final String? proveedorNombre,
    required final bool activo,
  }) = _$InsumoImpl;
  const _Insumo._() : super._();

  factory _Insumo.fromJson(Map<String, dynamic> json) = _$InsumoImpl.fromJson;

  @override
  String get id;
  @override
  String get nombre;
  @override
  String? get descripcion;
  @override
  String? get unidad;
  @override
  int get stock;
  @override
  @JsonKey(name: 'stock_minimo')
  int get stockMinimo;
  @override
  @JsonKey(name: 'id_proveedor')
  String? get idProveedor; // Nombre embebido desde PostgREST: proveedores(nombre)
  @override
  @JsonKey(name: 'proveedores', fromJson: _nombreEmbebido)
  String? get proveedorNombre;
  @override
  bool get activo;

  /// Create a copy of Insumo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InsumoImplCopyWith<_$InsumoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
