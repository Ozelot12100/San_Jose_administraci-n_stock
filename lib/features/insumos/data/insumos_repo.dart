import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_clients.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../domain/insumo.dart';

const _selectConProveedor = '*, proveedores(nombre)';

class InsumosRepo {
  InsumosRepo(this._ref);
  final Ref _ref;

  Future<List<Insumo>> listar({bool incluirInactivos = false}) async {
    var query = _ref
        .read(supabaseProvider)
        .from('insumos')
        .select(_selectConProveedor);
    if (!incluirInactivos) query = query.eq('activo', true);
    final filas = await query.order('nombre', ascending: true);
    return filas.map(Insumo.fromJson).toList();
  }

  /// Alertas: vista insumos_bajo_stock (stock <= stock_minimo, con RLS).
  Future<List<Insumo>> bajoStock() async {
    final filas = await _ref
        .read(supabaseProvider)
        .from('insumos_bajo_stock')
        .select()
        .order('stock', ascending: true);
    return filas.map(Insumo.fromJson).toList();
  }

  Future<void> guardar({
    String? id,
    required String nombre,
    String? descripcion,
    String? unidad,
    required int stockMinimo,
    String? idProveedor,
    int? stockInicial,
  }) async {
    final perfil = _ref.read(perfilActualProvider);
    if (perfil == null) throw StateError('Sin sesión activa');

    final datos = {
      'nombre': nombre.trim(),
      'descripcion':
          descripcion?.trim().isEmpty ?? true ? null : descripcion!.trim(),
      'unidad': unidad?.trim().isEmpty ?? true ? null : unidad!.trim(),
      'stock_minimo': stockMinimo,
      'id_proveedor': idProveedor,
    };
    final tabla = _ref.read(supabaseProvider).from('insumos');
    if (id == null) {
      // El stock inicial solo se fija al CREAR; después, solo movimientos.
      await tabla.insert({
        ...datos,
        'tenant_id': perfil.tenantId,
        'stock': stockInicial ?? 0,
      });
    } else {
      await tabla.update(datos).eq('id', id);
    }
  }

  Future<void> activar(String id, bool activo) async {
    await _ref
        .read(supabaseProvider)
        .from('insumos')
        .update({'activo': activo}).eq('id', id);
  }
}

final insumosRepoProvider = Provider<InsumosRepo>(InsumosRepo.new);

final insumosProvider = FutureProvider<List<Insumo>>(
  (ref) => ref.watch(insumosRepoProvider).listar(),
);

final insumosBajoStockProvider = FutureProvider<List<Insumo>>(
  (ref) => ref.watch(insumosRepoProvider).bajoStock(),
);
