// Preferencia de tema: arranca en sistema, carga lo persistido y guarda
// con el contrato 'theme' = light|dark|system.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:san_jose_sistema_de_inventario/core/tema_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer contenedor() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(temaProvider, (_, _) {});
    return c;
  }

  test('sin preferencia guardada → sistema', () async {
    SharedPreferences.setMockInitialValues({});
    final c = contenedor();
    await Future<void>.delayed(Duration.zero); // deja correr _cargar()
    expect(c.read(temaProvider), ThemeMode.system);
  });

  test('carga la preferencia persistida al arrancar', () async {
    SharedPreferences.setMockInitialValues({'theme': 'dark'});
    final c = contenedor();
    await Future<void>.delayed(Duration.zero);
    expect(c.read(temaProvider), ThemeMode.dark);
  });

  test('fijar() cambia el estado y persiste el valor del contrato', () async {
    SharedPreferences.setMockInitialValues({});
    final c = contenedor();
    await c.read(temaProvider.notifier).fijar(ThemeMode.light);
    expect(c.read(temaProvider), ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme'), 'light');
  });

  test('un valor corrupto en storage cae a sistema', () async {
    SharedPreferences.setMockInitialValues({'theme': 'fucsia'});
    final c = contenedor();
    await Future<void>.delayed(Duration.zero);
    expect(c.read(temaProvider), ThemeMode.system);
  });
}
