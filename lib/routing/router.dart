import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/cambiar_contrasena_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/sesion_controller.dart';
import '../features/catalogos/presentation/areas_screen.dart';
import '../features/catalogos/presentation/proveedores_screen.dart';
import '../features/cuenta/presentation/cuenta_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/insumos/presentation/insumos_screen.dart';
import '../features/layout/shell_scaffold.dart';
import '../features/movimientos/presentation/movimientos_screen.dart';
import '../features/reportes/presentation/reportes_screen.dart';
import '../features/usuarios/presentation/usuarios_screen.dart';

/// Rutas que requieren rol administrador (el guard del router las protege;
/// RLS en la BD vuelve a validar aunque alguien fuerce la URL).
const _rutasAdmin = {'/proveedores', '/areas', '/usuarios', '/reportes'};

/// Tabla de decisión del guard: a dónde redirigir (o null para dejar pasar)
/// según el estado de sesión y el destino pedido. Función pura para poder
/// testearla sin montar el router.
@visibleForTesting
String? decidirRedirect(SesionEstado sesion, String destino) {
  if (sesion is SesionCargando || sesion is SesionErrorCarga) {
    // El error de carga también vive en /arranque: ahí se ofrece reintentar
    // sin degradar la sesión.
    return destino == '/arranque' ? null : '/arranque';
  }
  if (sesion is SesionAnonima) {
    return destino == '/login' ? null : '/login';
  }

  final perfil = (sesion as SesionActiva).perfil;
  if (perfil.debeCambiarContrasena) {
    return destino == '/cambiar-contrasena' ? null : '/cambiar-contrasena';
  }
  if (destino == '/login' ||
      destino == '/arranque' ||
      destino == '/cambiar-contrasena') {
    return '/';
  }
  if (!perfil.esAdmin && _rutasAdmin.contains(destino)) return '/';
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-evalúa redirect cuando cambia la sesión sin recrear el router.
  final refresco = ValueNotifier(0);
  ref
    ..listen(sesionProvider, (_, _) => refresco.value++)
    ..onDispose(refresco.dispose);

  return GoRouter(
    debugLogDiagnostics: kDebugMode,
    initialLocation: '/',
    refreshListenable: refresco,
    redirect: (context, estado) =>
        decidirRedirect(ref.read(sesionProvider), estado.matchedLocation),
    routes: [
      GoRoute(
        path: '/arranque',
        builder: (_, _) => const _PantallaArranque(),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/cambiar-contrasena',
        builder: (_, _) => const CambiarContrasenaScreen(),
      ),
      ShellRoute(
        builder: (_, _, hijo) => ShellScaffold(child: hijo),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
          GoRoute(path: '/insumos', builder: (_, _) => const InsumosScreen()),
          GoRoute(
            path: '/movimientos',
            builder: (_, _) => const MovimientosScreen(),
          ),
          GoRoute(
            path: '/proveedores',
            builder: (_, _) => const ProveedoresScreen(),
          ),
          GoRoute(path: '/areas', builder: (_, _) => const AreasScreen()),
          GoRoute(
            path: '/usuarios',
            builder: (_, _) => const UsuariosScreen(),
          ),
          GoRoute(
            path: '/reportes',
            builder: (_, _) => const ReportesScreen(),
          ),
          GoRoute(path: '/cuenta', builder: (_, _) => const CuentaScreen()),
        ],
      ),
    ],
  );
});

/// Pantalla de /arranque: spinner mientras carga la sesión y, si el perfil
/// no se pudo cargar (red caída), el error con reintento — sin degradar la
/// sesión ni expulsar al login.
class _PantallaArranque extends ConsumerWidget {
  const _PantallaArranque();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    if (sesion is! SesionErrorCarga) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48),
              const SizedBox(height: 16),
              const Text(
                'No se pudo cargar tu perfil.\nRevisa tu conexión.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ref
                    .read(sesionProvider.notifier)
                    .reintentarCargarPerfil(),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(sesionProvider.notifier).cerrarSesion(),
                child: const Text('Cerrar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
