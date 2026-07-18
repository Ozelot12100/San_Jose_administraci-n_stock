// Validadores compartidos: la primera línea de defensa contra datos sin
// sentido (la BD tiene topes espejo más generosos en 0004_validaciones.sql).
import 'package:flutter_test/flutter_test.dart';
import 'package:san_jose_sistema_de_inventario/core/validadores.dart';

void main() {
  group('validarCantidad', () {
    test('rechaza vacío, cero y no-números', () {
      expect(validarCantidad(null), isNotNull);
      expect(validarCantidad(''), isNotNull);
      expect(validarCantidad('0'), isNotNull);
      expect(validarCantidad('abc'), isNotNull);
      expect(validarCantidad('1.5'), isNotNull);
    });

    test('rechaza cantidades por encima del tope (typo de dígitos)', () {
      expect(validarCantidad('1000000'), isNotNull);
      expect(validarCantidad('2147483648'), isNotNull); // overflow de int4
    });

    test('acepta el rango operativo completo', () {
      expect(validarCantidad('1'), isNull);
      expect(validarCantidad('999999'), isNull);
    });
  });

  group('validarEnteroDeStock', () {
    test('acepta 0 (un mínimo sin configurar es válido)', () {
      expect(validarEnteroDeStock('0'), isNull);
    });
    test('rechaza vacío, negativos imposibles y tope', () {
      expect(validarEnteroDeStock(''), isNotNull);
      expect(validarEnteroDeStock('-1'), isNotNull);
      expect(validarEnteroDeStock('1000000'), isNotNull);
    });
  });

  group('validarEmail (misma vara que la Edge Function)', () {
    test('rechaza lo que el backend rechazaría', () {
      expect(validarEmail('a@b'), isNotNull); // sin punto en dominio
      expect(validarEmail('sin-arroba'), isNotNull);
      expect(validarEmail('con espacios@x.com'), isNotNull);
      expect(validarEmail(''), isNotNull);
    });
    test('acepta correos normales', () {
      expect(validarEmail('ana@clinica.com'), isNull);
      expect(validarEmail('  ana@clinica.com  '), isNull); // se recorta
    });
  });

  group('validarTelefono', () {
    test('es opcional: vacío pasa', () {
      expect(validarTelefono(null), isNull);
      expect(validarTelefono(''), isNull);
      expect(validarTelefono('   '), isNull);
    });
    test('"no tengo" deja de ser un teléfono válido', () {
      expect(validarTelefono('no tengo'), isNotNull);
      expect(validarTelefono('55-CLINICA'), isNotNull);
    });
    test('rechaza secuencias demasiado cortas', () {
      expect(validarTelefono('123'), isNotNull);
    });
    test('acepta formatos comunes de México', () {
      expect(validarTelefono('555-0100'), isNull);
      expect(validarTelefono('+52 (662) 123 4567'), isNull);
      expect(validarTelefono('6621234567'), isNull);
    });
  });

  group('esSalidaGrande', () {
    test('más de la mitad del stock pide confirmación', () {
      expect(esSalidaGrande(stock: 100, cantidad: 51), isTrue);
      expect(esSalidaGrande(stock: 100, cantidad: 50), isFalse);
    });
    test('con stock chico no molesta', () {
      expect(esSalidaGrande(stock: 9, cantidad: 9), isFalse);
      expect(esSalidaGrande(stock: 10, cantidad: 6), isTrue);
    });
  });

  group('quedaBajoMinimo', () {
    test('avisa cuando la salida cruza el punto de reorden', () {
      expect(
          quedaBajoMinimo(stock: 20, cantidad: 15, stockMinimo: 8), isTrue);
      expect(
          quedaBajoMinimo(stock: 20, cantidad: 5, stockMinimo: 8), isFalse);
    });
    test('sin mínimo configurado no avisa (sería ruido)', () {
      expect(
          quedaBajoMinimo(stock: 5, cantidad: 5, stockMinimo: 0), isFalse);
    });
  });
}
