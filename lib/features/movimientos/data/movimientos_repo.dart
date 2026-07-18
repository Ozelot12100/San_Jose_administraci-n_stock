import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_clients.dart';
import '../domain/movimiento.dart';

const _selectConNombres =
    '*, insumos(nombre), areas(nombre), perfiles(nombre_completo)';

/// Adaptador de transporte: aplana los joins de PostgREST a las claves
/// planas del dominio (pueden faltar según el select).
@visibleForTesting
Map<String, dynamic> aplanarMovimiento(Map<String, dynamic> fila) => {
      ...fila,
      'insumo_nombre': switch (fila['insumos']) {
        {'nombre': final String n} => n,
        _ => null,
      },
      'area_nombre': switch (fila['areas']) {
        {'nombre': final String n} => n,
        _ => null,
      },
      'usuario_nombre': switch (fila['perfiles']) {
        {'nombre_completo': final String n} => n,
        _ => null,
      },
    };

/// Filtros de la lista de movimientos. Inmutable para usarse como family key.
class FiltroMovimientos {
  const FiltroMovimientos({
    this.desdeUtc,
    this.hastaUtc,
    this.tipo,
    this.idInsumo,
    this.idArea,
    this.limite = 300,
  });

  final DateTime? desdeUtc;
  final DateTime? hastaUtc;
  final TipoMovimiento? tipo;
  final String? idInsumo;
  final String? idArea;
  final int limite;

  @override
  bool operator ==(Object other) =>
      other is FiltroMovimientos &&
      other.desdeUtc == desdeUtc &&
      other.hastaUtc == hastaUtc &&
      other.tipo == tipo &&
      other.idInsumo == idInsumo &&
      other.idArea == idArea &&
      other.limite == limite;

  @override
  int get hashCode =>
      Object.hash(desdeUtc, hastaUtc, tipo, idInsumo, idArea, limite);
}

class MovimientosRepo {
  MovimientosRepo(this._ref);
  final Ref _ref;

  Future<List<Movimiento>> listar(FiltroMovimientos f) async {
    var query = _ref
        .read(supabaseProvider)
        .from('movimientos')
        .select(_selectConNombres);
    if (f.desdeUtc != null) {
      query = query.gte('fecha_utc', f.desdeUtc!.toIso8601String());
    }
    if (f.hastaUtc != null) {
      query = query.lte('fecha_utc', f.hastaUtc!.toIso8601String());
    }
    if (f.tipo != null) query = query.eq('tipo', f.tipo!.name);
    if (f.idInsumo != null) query = query.eq('id_insumo', f.idInsumo!);
    if (f.idArea != null) query = query.eq('id_area', f.idArea!);

    final filas = await query
        .order('fecha_utc', ascending: false)
        .limit(f.limite);
    return [for (final f in filas) Movimiento.fromJson(aplanarMovimiento(f))];
  }

  /// Entrada/salida vía RPC atómica (valida rol/área y bloquea la fila).
  Future<void> registrar({
    required String idInsumo,
    required TipoMovimiento tipo,
    required int cantidad,
    required String idArea,
    String? observaciones,
  }) async {
    assert(tipo != TipoMovimiento.ajuste, 'los ajustes usan ajustarStock');
    await _ref.read(supabaseProvider).rpc('registrar_movimiento', params: {
      'p_insumo': idInsumo,
      'p_tipo': tipo.name,
      'p_cantidad': cantidad,
      'p_area': idArea,
      'p_observaciones': observaciones,
    });
  }

  /// Conteo físico (solo admin): fija stock absoluto y deja rastro 'ajuste'.
  Future<void> ajustarStock({
    required String idInsumo,
    required String idArea,
    required int nuevoStock,
    String? observaciones,
  }) async {
    await _ref.read(supabaseProvider).rpc('ajustar_stock', params: {
      'p_insumo': idInsumo,
      'p_area': idArea,
      'p_nuevo_stock': nuevoStock,
      'p_observaciones': observaciones,
    });
  }
}

final movimientosRepoProvider = Provider<MovimientosRepo>(MovimientosRepo.new);

/// autoDispose: cada combinación de filtros (fechas arbitrarias incluidas)
/// crea una entrada de caché propia; sin autoDispose ninguna se liberaba y
/// la memoria crecía sin tope en sesiones largas.
final movimientosProvider =
    FutureProvider.autoDispose.family<List<Movimiento>, FiltroMovimientos>(
  (ref, filtro) => ref.watch(movimientosRepoProvider).listar(filtro),
);
