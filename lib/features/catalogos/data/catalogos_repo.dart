import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_clients.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../domain/area.dart';
import '../domain/proveedor.dart';

/// Catálogos (áreas y proveedores). RLS garantiza el tenant; el id_tenant
/// se envía en los INSERT porque la política WITH CHECK lo exige.
class CatalogosRepo {
  CatalogosRepo(this._ref);
  final Ref _ref;

  String get _tenantId {
    final perfil = _ref.read(perfilActualProvider);
    if (perfil == null) throw StateError('Sin sesión activa');
    return perfil.tenantId;
  }

  // ----------------------------- Áreas -----------------------------
  Future<List<Area>> areas({bool incluirInactivas = false}) async {
    var query = _ref.read(supabaseProvider).from('areas').select();
    if (!incluirInactivas) query = query.eq('activo', true);
    final filas = await query.order('nombre', ascending: true);
    return filas.map(Area.fromJson).toList();
  }

  Future<void> crearArea(String nombre) async {
    await _ref.read(supabaseProvider).from('areas').insert({
      'id_tenant': _tenantId,
      'nombre': nombre.trim(),
    });
  }

  Future<void> renombrarArea(String id, String nombre) async {
    await _ref
        .read(supabaseProvider)
        .from('areas')
        .update({'nombre': nombre.trim()}).eq('id', id);
  }

  Future<void> activarArea(String id, bool activo) async {
    await _ref
        .read(supabaseProvider)
        .from('areas')
        .update({'activo': activo}).eq('id', id);
  }

  // -------------------------- Proveedores --------------------------
  Future<List<Proveedor>> proveedores({bool incluirInactivos = false}) async {
    var query = _ref.read(supabaseProvider).from('proveedores').select();
    if (!incluirInactivos) query = query.eq('activo', true);
    final filas = await query.order('nombre', ascending: true);
    return filas.map(Proveedor.fromJson).toList();
  }

  Future<void> guardarProveedor({
    String? id,
    required String nombre,
    String? telefono,
    String? direccion,
  }) async {
    final datos = {
      'nombre': nombre.trim(),
      'telefono': telefono?.trim().isEmpty ?? true ? null : telefono!.trim(),
      'direccion': direccion?.trim().isEmpty ?? true ? null : direccion!.trim(),
    };
    final tabla = _ref.read(supabaseProvider).from('proveedores');
    if (id == null) {
      await tabla.insert({...datos, 'id_tenant': _tenantId});
    } else {
      await tabla.update(datos).eq('id', id);
    }
  }

  Future<void> activarProveedor(String id, bool activo) async {
    await _ref
        .read(supabaseProvider)
        .from('proveedores')
        .update({'activo': activo}).eq('id', id);
  }
}

final catalogosRepoProvider = Provider<CatalogosRepo>(CatalogosRepo.new);

final areasProvider = FutureProvider<List<Area>>(
  (ref) => ref.watch(catalogosRepoProvider).areas(),
);

final areasTodasProvider = FutureProvider<List<Area>>(
  (ref) => ref.watch(catalogosRepoProvider).areas(incluirInactivas: true),
);

final proveedoresProvider = FutureProvider<List<Proveedor>>(
  (ref) => ref.watch(catalogosRepoProvider).proveedores(),
);

final proveedoresTodosProvider = FutureProvider<List<Proveedor>>(
  (ref) => ref.watch(catalogosRepoProvider).proveedores(incluirInactivos: true),
);
