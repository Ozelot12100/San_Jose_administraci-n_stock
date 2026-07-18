import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencia de tema del usuario: Sistema / Claro / Oscuro.
///
/// Persiste en shared_preferences (en web: localStorage) bajo la clave
/// 'theme' con valores 'light' | 'dark' | 'system' — mismo contrato que
/// usa family-hub, por si algún día se comparte infraestructura.
/// La preferencia es del DISPOSITIVO, no del perfil: en una clínica la
/// misma PC la usan varias personas y el tema es ergonomía del puesto.
const _clave = 'theme';

class TemaController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _cargar();
    return ThemeMode.system;
  }

  Future<void> _cargar() async {
    final prefs = await SharedPreferences.getInstance();
    state = switch (prefs.getString(_clave)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> fijar(ThemeMode modo) async {
    state = modo;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clave, switch (modo) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }
}

final temaProvider =
    NotifierProvider<TemaController, ThemeMode>(TemaController.new);
