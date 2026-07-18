// Generador de contraseñas temporales: se dicta en voz alta o se apunta en
// un papelito, así que además de fuerte tiene que ser legible sin ambigüedad.
import 'package:flutter_test/flutter_test.dart';
import 'package:san_jose_sistema_de_inventario/core/contrasenas.dart';

void main() {
  test('longitud por defecto 12 y respeta la pedida', () {
    expect(generarContrasenaTemporal().length, 12);
    expect(generarContrasenaTemporal(longitud: 16).length, 16);
  });

  test('cumple la política: mayúscula, minúscula y dígito presentes', () {
    // 200 corridas: si alguna clase pudiera faltar, aquí se cae.
    for (var i = 0; i < 200; i++) {
      final p = generarContrasenaTemporal();
      expect(p, matches(RegExp(r'[A-Z]')), reason: 'sin mayúscula: $p');
      expect(p, matches(RegExp(r'[a-z]')), reason: 'sin minúscula: $p');
      expect(p, matches(RegExp(r'[0-9]')), reason: 'sin dígito: $p');
      expect(p.length >= 8, isTrue, reason: 'mínimo de la política');
    }
  });

  test('nunca usa caracteres ambiguos (0/O, 1/l/I)', () {
    for (var i = 0; i < 200; i++) {
      expect(generarContrasenaTemporal(),
          isNot(matches(RegExp(r'[0O1lI]'))));
    }
  });

  test('no repite (aleatoriedad básica)', () {
    final unas = {for (var i = 0; i < 50; i++) generarContrasenaTemporal()};
    expect(unas.length, 50);
  });
}
