// ignore_for_file: invalid_annotation_target -- @JsonKey en constructores
// freezed es el patrón oficial; freezed lo propaga al código generado.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'perfil.freezed.dart';
part 'perfil.g.dart';

enum RolUsuario {
  @JsonValue('administrador')
  administrador,
  @JsonValue('empleado')
  empleado,
}

@freezed
abstract class Perfil with _$Perfil {
  const Perfil._();

  const factory Perfil({
    required String id,
    @JsonKey(name: 'id_tenant') required String tenantId,
    required String email,
    @JsonKey(name: 'nombre_completo') required String nombreCompleto,
    required RolUsuario rol,
    @JsonKey(name: 'id_area') String? idArea,
    required bool activo,
    @JsonKey(name: 'debe_cambiar_contrasena')
    @Default(false)
    bool debeCambiarContrasena,
  }) = _Perfil;

  factory Perfil.fromJson(Map<String, dynamic> json) => _$PerfilFromJson(json);

  bool get esAdmin => rol == RolUsuario.administrador;
}
