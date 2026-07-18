import 'package:freezed_annotation/freezed_annotation.dart';

part 'proveedor.freezed.dart';
part 'proveedor.g.dart';

@freezed
abstract class Proveedor with _$Proveedor {
  const factory Proveedor({
    required String id,
    required String nombre,
    String? telefono,
    String? direccion,
    required bool activo,
  }) = _Proveedor;

  factory Proveedor.fromJson(Map<String, dynamic> json) =>
      _$ProveedorFromJson(json);
}
