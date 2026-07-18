import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_clients.dart';
import '../../auth/presentation/sesion_controller.dart';
import '../domain/insumo.dart';

const _selectConProveedor = '*, proveedores(nombre)';

/// Adaptador de transporte: aplana el join de PostgREST a la clave plana
/// del dominio. El proveedor llega en dos formas y hay que aceptar las dos:
///
///  - `insumos` con join -> anidado: `proveedores: {nombre: X}`
///  - la vista `insumos_bajo_stock` -> columna plana: `proveedor_nombre`
///
/// Leer solo la anidada hacía que TODAS las alertas del panel dijeran "sin
/// proveedor", que es justo la pantalla desde la que se pide material.
@visibleForTesting
Map<String, dynamic> aplanarInsumo(Map<String, dynamic> fila) => {
      ...fila,
      'proveedor_nombre': switch (fila['proveedores']) {
        {'nombre': final String n} => n,
        _ => fila['proveedor_nombre'],
      },
    };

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
    return [for (final f in filas) Insumo.fromJson(aplanarInsumo(f))];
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

  /// Crea o edita un insumo.
  ///
  /// El stock NUNCA se escribe directo: la BD lo impide desde 0005 (`grant`
  /// por columna) porque un stock sin movimiento que lo explique rompe el
  /// historial. Si el alta trae stock inicial, se registra como una entrada
  /// por la RPC y queda constancia de dónde salió el material.
  Future<void> guardar({
    String? id,
    required String nombre,
    String? descripcion,
    String? unidad,
    required int stockMinimo,
    String? idProveedor,
    int stockInicial = 0,
    String? idAreaStockInicial,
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
    final cliente = _ref.read(supabaseProvider);

    if (id != null) {
      await cliente.from('insumos').update(datos).eq('id', id);
      return;
    }

    final creado = await cliente
        .from('insumos')
        .insert({...datos, 'id_tenant': perfil.tenantId})
        .select('id')
        .single();

    if (stockInicial > 0) {
      if (idAreaStockInicial == null) {
        throw ArgumentError('Falta el área del stock inicial');
      }
      await cliente.rpc('registrar_movimiento', params: {
        'p_insumo': creado['id'],
        'p_tipo': 'entrada',
        'p_cantidad': stockInicial,
        'p_area': idAreaStockInicial,
        'p_observaciones': 'Stock inicial al dar de alta el insumo',
      });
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
