import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:san_jose_sistema_de_inventario/core/supabase_clients.dart';
import 'package:san_jose_sistema_de_inventario/features/auth/presentation/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoTrueClient extends Mock implements GoTrueClient {}

void main() {
  late _MockSupabaseClient client;
  late _MockGoTrueClient auth;
  late StreamController<AuthState> authStream;

  setUp(() {
    client = _MockSupabaseClient();
    auth = _MockGoTrueClient();
    authStream = StreamController<AuthState>.broadcast();
    when(() => client.auth).thenReturn(auth);
    when(() => auth.onAuthStateChange).thenAnswer((_) => authStream.stream);
    when(() => auth.currentUser).thenReturn(null);
  });

  tearDown(() => authStream.close());

  Widget app() => ProviderScope(
        overrides: [supabaseProvider.overrideWithValue(client)],
        child: const MaterialApp(home: LoginScreen()),
      );

  testWidgets('valida correo y contraseña antes de llamar a la red',
      (tester) async {
    await tester.pumpWidget(app());

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();

    expect(find.text('Escribe un correo válido'), findsOneWidget);
    expect(find.text('Escribe tu contraseña'), findsOneWidget);
    verifyNever(() => auth.signInWithPassword(
        email: any(named: 'email'), password: any(named: 'password')));
  });

  testWidgets('con datos válidos llama a signInWithPassword', (tester) async {
    when(() => auth.signInWithPassword(
            email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => AuthResponse());

    await tester.pumpWidget(app());
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo electrónico'),
        'admin@sanjose.local');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'), 'Admin123!');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    verify(() => auth.signInWithPassword(
        email: 'admin@sanjose.local', password: 'Admin123!')).called(1);
  });

  testWidgets('muestra el error traducido si las credenciales fallan',
      (tester) async {
    when(() => auth.signInWithPassword(
            email: any(named: 'email'), password: any(named: 'password')))
        .thenThrow(const AuthApiException('Invalid login credentials',
            code: 'invalid_credentials'));

    await tester.pumpWidget(app());
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo electrónico'),
        'admin@sanjose.local');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'), 'mala');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
  });
}
