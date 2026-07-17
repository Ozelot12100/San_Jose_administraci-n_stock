// Máquina de estados de sesión (SesionController).
// Reglas: la sesión arranca cargando; sin usuario es anónima; con perfil
// activo es activa; cuenta sin perfil o desactivada = signOut inmediato.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:san_jose_sistema_de_inventario/core/supabase_clients.dart';
import 'package:san_jose_sistema_de_inventario/features/auth/presentation/sesion_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoTrueClient extends Mock implements GoTrueClient {}

/// Resultado awaitable de maybeSingle(): delega then() a un Future real,
/// que es lo único que usa `await`. El Future se crea perezosamente para
/// que un Future.error no quede "sin escuchar" antes de que alguien
/// haga await (el framework de test lo reportaría como error de zona).
class _FakeResultado extends Fake
    implements PostgrestTransformBuilder<PostgrestMap?> {
  _FakeResultado(this._crearFuture);
  final Future<PostgrestMap?> Function() _crearFuture;
  @override
  Future<U> then<U>(FutureOr<U> Function(PostgrestMap? value) onValue,
          {Function? onError}) =>
      _crearFuture().then(onValue, onError: onError);
}

class _FakeFiltro extends Fake
    implements PostgrestFilterBuilder<PostgrestList> {
  _FakeFiltro(this._resultado);
  final _FakeResultado _resultado;
  @override
  PostgrestFilterBuilder<PostgrestList> eq(String column, Object value) =>
      this;
  @override
  PostgrestTransformBuilder<PostgrestMap?> maybeSingle() => _resultado;
}

class _FakeTabla extends Fake implements SupabaseQueryBuilder {
  _FakeTabla(this._filtro);
  final _FakeFiltro _filtro;
  @override
  PostgrestFilterBuilder<PostgrestList> select([String columns = '*']) =>
      _filtro;
}

void main() {
  late _MockSupabaseClient client;
  late _MockGoTrueClient auth;
  late StreamController<AuthState> authStream;

  final usuario = User(
    id: 'u1',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );

  const filaPerfilActivo = <String, dynamic>{
    'id': 'u1',
    'id_tenant': 't1',
    'email': 'ana@x.com',
    'nombre_completo': 'Ana',
    'rol': 'administrador',
    'id_area': null,
    'activo': true,
    'debe_cambiar_contrasena': false,
  };

  setUp(() {
    client = _MockSupabaseClient();
    auth = _MockGoTrueClient();
    authStream = StreamController<AuthState>.broadcast();
    when(() => client.auth).thenReturn(auth);
    when(() => auth.onAuthStateChange).thenAnswer((_) => authStream.stream);
    when(() => auth.currentUser).thenReturn(null);
    when(() => auth.signOut()).thenAnswer((_) async {});
  });

  tearDown(() => authStream.close());

  ProviderContainer contenedor() {
    final c = ProviderContainer(
      overrides: [supabaseProvider.overrideWithValue(client)],
    );
    addTearDown(c.dispose);
    // Mantiene vivo el provider durante el test.
    c.listen(sesionProvider, (_, __) {});
    return c;
  }

  void perfilesDevuelve(Future<PostgrestMap?> Function() resultado) {
    when(() => client.from('perfiles'))
        .thenAnswer((_) => _FakeTabla(_FakeFiltro(_FakeResultado(resultado))));
  }

  test('arranca en SesionCargando hasta que Auth emite', () {
    final c = contenedor();
    expect(c.read(sesionProvider), isA<SesionCargando>());
  });

  test('initialSession sin usuario → SesionAnonima', () async {
    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.initialSession, null));
    await pumpEventQueue();
    expect(c.read(sesionProvider), isA<SesionAnonima>());
  });

  test('signedIn con perfil activo → SesionActiva con el perfil cargado',
      () async {
    when(() => auth.currentUser).thenReturn(usuario);
    perfilesDevuelve(() => Future.value(filaPerfilActivo));

    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.signedIn, null));
    await pumpEventQueue();

    final estado = c.read(sesionProvider);
    expect(estado, isA<SesionActiva>());
    final perfil = (estado as SesionActiva).perfil;
    expect(perfil.email, 'ana@x.com');
    expect(perfil.esAdmin, isTrue);
    expect(perfil.debeCambiarContrasena, isFalse);
  });

  test('cuenta sin perfil → signOut inmediato y SesionAnonima', () async {
    when(() => auth.currentUser).thenReturn(usuario);
    perfilesDevuelve(() => Future.value(null));

    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.signedIn, null));
    await pumpEventQueue();

    expect(c.read(sesionProvider), isA<SesionAnonima>());
    verify(() => auth.signOut()).called(1);
  });

  test('perfil desactivado → signOut inmediato y SesionAnonima', () async {
    when(() => auth.currentUser).thenReturn(usuario);
    perfilesDevuelve(
        () => Future.value({...filaPerfilActivo, 'activo': false}));

    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.signedIn, null));
    await pumpEventQueue();

    expect(c.read(sesionProvider), isA<SesionAnonima>());
    verify(() => auth.signOut()).called(1);
  });

  test('signedOut → SesionAnonima', () async {
    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.signedOut, null));
    await pumpEventQueue();
    expect(c.read(sesionProvider), isA<SesionAnonima>());
  });

  // Bug v1 arreglado: un fallo de red al cargar el perfil NO degrada la
  // sesión a anónima (eso expulsaba al login con cada parpadeo del wifi);
  // queda en SesionErrorCarga, con reintento y sin signOut.
  test('fallo de red al cargar perfil → SesionErrorCarga sin signOut',
      () async {
    when(() => auth.currentUser).thenReturn(usuario);
    perfilesDevuelve(() => Future.error(Exception('sin red')));

    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.signedIn, null));
    await pumpEventQueue();

    expect(c.read(sesionProvider), isA<SesionErrorCarga>());
    verifyNever(() => auth.signOut());
  });

  test('reintentarCargarPerfil recupera la sesión cuando vuelve la red',
      () async {
    when(() => auth.currentUser).thenReturn(usuario);
    // Primera carga: falla. Reintento: perfil correcto.
    final respuestas = <Future<PostgrestMap?> Function()>[
      () => Future.error(Exception('sin red')),
      () => Future.value(filaPerfilActivo),
    ];
    perfilesDevuelve(() => respuestas.removeAt(0)());

    final c = contenedor();
    authStream.add(const AuthState(AuthChangeEvent.signedIn, null));
    await pumpEventQueue();
    expect(c.read(sesionProvider), isA<SesionErrorCarga>());

    await c.read(sesionProvider.notifier).reintentarCargarPerfil();
    expect(c.read(sesionProvider), isA<SesionActiva>());
    verifyNever(() => auth.signOut());
  });
}
