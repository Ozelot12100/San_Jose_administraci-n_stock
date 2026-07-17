import 'package:flutter_test/flutter_test.dart';
import 'package:san_jose_sistema_de_inventario/features/auth/domain/perfil.dart';
import 'package:san_jose_sistema_de_inventario/features/catalogos/domain/area.dart';
import 'package:san_jose_sistema_de_inventario/features/catalogos/domain/proveedor.dart';
import 'package:san_jose_sistema_de_inventario/features/insumos/data/insumos_repo.dart';
import 'package:san_jose_sistema_de_inventario/features/insumos/domain/insumo.dart';
import 'package:san_jose_sistema_de_inventario/features/movimientos/data/movimientos_repo.dart';
import 'package:san_jose_sistema_de_inventario/features/movimientos/domain/movimiento.dart';

void main() {
  test('Perfil.fromJson parsea rol y bandera de contraseña', () {
    final perfil = Perfil.fromJson(const {
      'id': 'u1',
      'id_tenant': 't1',
      'email': 'ana@x.com',
      'nombre_completo': 'Ana',
      'rol': 'administrador',
      'id_area': null,
      'activo': true,
      'debe_cambiar_contrasena': true,
    });
    expect(perfil.esAdmin, isTrue);
    expect(perfil.debeCambiarContrasena, isTrue);
    expect(perfil.idArea, isNull);
  });

  // El desanidado de los joins de PostgREST vive en la capa de datos
  // (aplanarInsumo/aplanarMovimiento); el dominio solo lee claves planas.
  test('aplanarInsumo + fromJson leen el join embebido y bajoStock', () {
    final insumo = Insumo.fromJson(aplanarInsumo(const {
      'id': 'i1',
      'nombre': 'Jeringa',
      'descripcion': null,
      'unidad': 'pieza',
      'stock': 5,
      'stock_minimo': 10,
      'id_proveedor': 'p1',
      'proveedores': {'nombre': 'Distribuidora Norte'},
      'activo': true,
    }));
    expect(insumo.proveedorNombre, 'Distribuidora Norte');
    expect(insumo.bajoStock, isTrue);
  });

  test('aplanarInsumo tolera proveedor ausente (sin dummies id=0)', () {
    final insumo = Insumo.fromJson(aplanarInsumo(const {
      'id': 'i2',
      'nombre': 'Gasa',
      'stock': 100,
      'stock_minimo': 10,
      'proveedores': null,
      'activo': true,
    }));
    expect(insumo.proveedorNombre, isNull);
    expect(insumo.bajoStock, isFalse);
  });

  // La vista insumos_bajo_stock (la que alimenta las alertas del panel) no
  // devuelve el join anidado sino una columna plana. Leer solo la anidada hacía
  // que TODAS las alertas dijeran "sin proveedor" justo en la pantalla desde la
  // que se pide material.
  test('aplanarInsumo respeta el proveedor plano de la vista bajo stock', () {
    final insumo = Insumo.fromJson(aplanarInsumo(const {
      'id': 'i3',
      'nombre': 'Alcohol etílico 70%',
      'unidad': 'botella',
      'stock': 4,
      'stock_minimo': 9,
      'id_proveedor': 'p3',
      'proveedor_nombre': 'Farmacéutica Vida S.A.',
      'activo': true,
    }));
    expect(insumo.proveedorNombre, 'Farmacéutica Vida S.A.');
    expect(insumo.bajoStock, isTrue);
  });

  test('Area y Proveedor parsean las filas de catálogo', () {
    final area = Area.fromJson(const {
      'id': 'a1',
      'nombre': 'Urgencias',
      'activo': true,
    });
    expect(area.nombre, 'Urgencias');

    final proveedor = Proveedor.fromJson(const {
      'id': 'p1',
      'nombre': 'Distribuidora Norte',
      'telefono': null,
      'direccion': 'Av. Siempre Viva 123',
      'activo': false,
    });
    expect(proveedor.telefono, isNull);
    expect(proveedor.activo, isFalse);
  });

  test('aplanarMovimiento + fromJson parsean tipo, fecha UTC y nombres', () {
    final mov = Movimiento.fromJson(aplanarMovimiento(const {
      'id': 'm1',
      'tipo': 'salida',
      'cantidad': 3,
      'fecha_utc': '2026-07-16T15:30:00+00:00',
      'id_insumo': 'i1',
      'id_usuario': 'u1',
      'id_area': 'a1',
      'observaciones': null,
      'insumos': {'nombre': 'Jeringa'},
      'areas': {'nombre': 'Urgencias'},
      'perfiles': {'nombre_completo': 'Ana'},
    }));
    expect(mov.tipo, TipoMovimiento.salida);
    expect(mov.fechaUtc.isUtc, isTrue);
    expect(mov.insumoNombre, 'Jeringa');
    expect(mov.areaNombre, 'Urgencias');
    expect(mov.usuarioNombre, 'Ana');
  });
}
