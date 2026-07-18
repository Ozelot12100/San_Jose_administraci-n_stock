// Tabla de decisión del guard del router (decidirRedirect).
// Es la seguridad de UI: anónimo al login, contraseña forzada sin escape,
// rutas de admin vetadas al empleado. La RLS del backend revalida todo,
// pero el guard es lo que el usuario ve.
import 'package:flutter_test/flutter_test.dart';
import 'package:san_jose_sistema_de_inventario/features/auth/domain/perfil.dart';
import 'package:san_jose_sistema_de_inventario/features/auth/presentation/sesion_controller.dart';
import 'package:san_jose_sistema_de_inventario/routing/router.dart';

const _admin = Perfil(
  id: 'u1',
  tenantId: 't1',
  email: 'admin@x.com',
  nombreCompleto: 'Admin',
  rol: RolUsuario.administrador,
  activo: true,
);

const _empleado = Perfil(
  id: 'u2',
  tenantId: 't1',
  email: 'empleado@x.com',
  nombreCompleto: 'Empleado',
  rol: RolUsuario.empleado,
  idArea: 'a1',
  activo: true,
);

void main() {
  group('sesión cargando', () {
    test('cualquier destino va a /arranque', () {
      expect(decidirRedirect(const SesionCargando(), '/'), '/arranque');
      expect(decidirRedirect(const SesionCargando(), '/insumos'), '/arranque');
    });
  });

  group('error de carga de perfil (red caída)', () {
    test('va a /arranque (reintento) sin degradar a login', () {
      expect(decidirRedirect(const SesionErrorCarga(), '/'), '/arranque');
      expect(decidirRedirect(const SesionErrorCarga(), '/insumos'), '/arranque');
    });

    test('en /arranque se queda', () {
      expect(decidirRedirect(const SesionErrorCarga(), '/arranque'), isNull);
    });
  });

  group('sesión anónima', () {
    test('cualquier destino va a /login', () {
      expect(decidirRedirect(const SesionAnonima(), '/'), '/login');
      expect(decidirRedirect(const SesionAnonima(), '/usuarios'), '/login');
    });

    test('en /login se queda', () {
      expect(decidirRedirect(const SesionAnonima(), '/login'), isNull);
    });
  });

  group('cambio de contraseña forzado', () {
    final forzado = SesionActiva(_empleado.copyWith(debeCambiarContrasena: true));

    test('no puede salir de /cambiar-contrasena', () {
      expect(decidirRedirect(forzado, '/'), '/cambiar-contrasena');
      expect(decidirRedirect(forzado, '/insumos'), '/cambiar-contrasena');
      expect(decidirRedirect(forzado, '/login'), '/cambiar-contrasena');
    });

    test('en /cambiar-contrasena se queda', () {
      expect(decidirRedirect(forzado, '/cambiar-contrasena'), isNull);
    });
  });

  group('sesión activa normal', () {
    test('login/arranque/cambiar-contrasena redirigen a /', () {
      final sesion = SesionActiva(_admin);
      expect(decidirRedirect(sesion, '/login'), '/');
      expect(decidirRedirect(sesion, '/arranque'), '/');
      expect(decidirRedirect(sesion, '/cambiar-contrasena'), '/');
    });

    test('las rutas normales pasan', () {
      expect(decidirRedirect(SesionActiva(_admin), '/'), isNull);
      expect(decidirRedirect(SesionActiva(_empleado), '/insumos'), isNull);
      expect(decidirRedirect(SesionActiva(_empleado), '/movimientos'), isNull);
    });

    test('/cuenta es para todos los roles (no es ruta de admin)', () {
      expect(decidirRedirect(SesionActiva(_empleado), '/cuenta'), isNull);
      expect(decidirRedirect(SesionActiva(_admin), '/cuenta'), isNull);
    });
  });

  group('rutas solo-admin', () {
    test('el empleado rebota a /', () {
      for (final ruta in ['/proveedores', '/areas', '/usuarios', '/reportes']) {
        expect(decidirRedirect(SesionActiva(_empleado), ruta), '/',
            reason: 'el empleado no debe entrar a $ruta');
      }
    });

    test('el admin pasa', () {
      for (final ruta in ['/proveedores', '/areas', '/usuarios', '/reportes']) {
        expect(decidirRedirect(SesionActiva(_admin), ruta), isNull,
            reason: 'el admin debe poder entrar a $ruta');
      }
    });
  });
}
