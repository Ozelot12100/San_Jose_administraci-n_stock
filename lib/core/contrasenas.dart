import 'dart:math';

/// Charset sin caracteres ambiguos (sin 0/O, 1/l/I): la contraseña temporal
/// se dicta en voz alta o se copia a mano, y "O" vs "0" en un papelito es
/// una llamada a soporte segura.
const _mayusculas = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
const _minusculas = 'abcdefghijkmnpqrstuvwxyz';
const _digitos = '23456789';

/// Genera una contraseña temporal de 12 caracteres con al menos una
/// mayúscula, una minúscula y un dígito, usando el RNG criptográfico de la
/// plataforma (en web: crypto.getRandomValues).
String generarContrasenaTemporal({int longitud = 12}) {
  assert(longitud >= 8, 'menos de 8 viola la política de contraseñas');
  final rng = Random.secure();
  final todos = _mayusculas + _minusculas + _digitos;

  // Una de cada clase garantizada; el resto uniforme sobre el charset.
  final letras = <String>[
    _mayusculas[rng.nextInt(_mayusculas.length)],
    _minusculas[rng.nextInt(_minusculas.length)],
    _digitos[rng.nextInt(_digitos.length)],
    for (var i = 3; i < longitud; i++) todos[rng.nextInt(todos.length)],
  ];

  // Barajar para que las clases garantizadas no queden siempre al frente.
  for (var i = letras.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final tmp = letras[i];
    letras[i] = letras[j];
    letras[j] = tmp;
  }
  return letras.join();
}
