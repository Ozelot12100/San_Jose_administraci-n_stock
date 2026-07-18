import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:san_jose_sistema_de_inventario/features/reportes/data/exportador.dart';

void main() {
  group('sanitizarCeldaCsv (anti formula-injection)', () {
    test('neutraliza celdas que Excel ejecutaría como fórmula', () {
      expect(sanitizarCeldaCsv('=cmd|/c calc'), "'=cmd|/c calc");
      expect(sanitizarCeldaCsv('+SUMA(A1:A9)'), "'+SUMA(A1:A9)");
      expect(sanitizarCeldaCsv('-2+3'), "'-2+3");
      expect(sanitizarCeldaCsv('@HOY()'), "'@HOY()");
      expect(sanitizarCeldaCsv('\tx'), "'\tx");
    });

    test('no altera valores inocuos', () {
      expect(sanitizarCeldaCsv('Guantes de nitrilo'), 'Guantes de nitrilo');
      expect(sanitizarCeldaCsv('123'), '123');
      expect(sanitizarCeldaCsv(''), '');
    });
  });

  group('generarCsv', () {
    test('emite BOM UTF-8, sanitiza y escapa comillas/comas', () {
      final bytes = generarCsv(const DatosReporte(
        titulo: 'Prueba',
        columnas: ['Nombre', 'Obs'],
        filas: [
          ['=peligro', 'tiene, coma'],
          ['normal', 'con "comillas"'],
        ],
      ));

      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);

      final texto = utf8.decode(bytes.sublist(3));
      final lineas = texto.trim().split('\n');
      expect(lineas, hasLength(3));
      expect(lineas[1], contains("'=peligro"));
      expect(lineas[1], contains('"tiene, coma"'));
      expect(lineas[2], contains('"con ""comillas"""'));
    });
  });
}
