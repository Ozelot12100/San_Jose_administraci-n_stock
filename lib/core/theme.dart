import 'package:flutter/material.dart';

import 'colores_semanticos.dart';

/// Tema "San José — Identidad Clínica", derivado del sistema de diseño de
/// Stitch (docs/brief-stitch-diseno.md): corporativo moderno con minimalismo
/// médico. Azul institucional #1A237E, superficies grisáceas, tarjetas blancas
/// con borde fino, tipografía Inter y formas de 12/16px.
abstract final class AppTheme {
  // --- Paleta base ---------------------------------------------------------
  static const _primario = Color(0xFF1A237E); // azul índigo institucional
  static const _primarioContenedor = Color(0xFFE8EAF6);
  static const _secundario = Color(0xFF006972); // teal clínico
  static const _fondo = Color(0xFFF5F6FA);
  static const _superficie = Color(0xFFFFFFFF);
  static const _superficieTenue = Color(0xFFF2F3F7);
  static const _textoPrincipal = Color(0xFF191C1F);
  static const _textoSecundario = Color(0xFF454652);
  static const _borde = Color(0xFFE2E5EC);
  static const _error = Color(0xFFBA1A1A);

  // Modo oscuro
  static const _primarioOscuro = Color(0xFF8C9EFF);
  static const _fondoOscuro = Color(0xFF12141C);
  static const _superficieOscura = Color(0xFF1A1D29);
  static const _superficieOscuraAlta = Color(0xFF222633);
  static const _textoOscuro = Color(0xFFE5E7EE);
  static const _textoOscuroSecundario = Color(0xFFA8AEC0);
  static const _bordeOscuro = Color(0xFF2E3344);

  /// Radios (sistema de formas del brief).
  static const radioTarjeta = 16.0;
  static const radioControl = 12.0;
  static const radioChip = 8.0;

  /// Sombra ambiental de tarjeta: 8px de desenfoque al 6%.
  static const sombraTarjeta = [
    BoxShadow(color: Color(0x0F141E50), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static ThemeData claro() => _construir(Brightness.light);
  static ThemeData oscuro() => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brillo) {
    final esOscuro = brillo == Brightness.dark;

    final esquema = esOscuro
        ? const ColorScheme.dark(
            primary: _primarioOscuro,
            onPrimary: Color(0xFF001A6E),
            primaryContainer: Color(0xFF2A3382),
            onPrimaryContainer: Color(0xFFE0E0FF),
            secondary: Color(0xFF75D5E2),
            onSecondary: Color(0xFF00363C),
            secondaryContainer: Color(0xFF004F56),
            onSecondaryContainer: Color(0xFF92F1FE),
            tertiary: Color(0xFF88D982),
            onTertiary: Color(0xFF003909),
            error: Color(0xFFFFB4AB),
            onError: Color(0xFF690005),
            errorContainer: Color(0xFF93000A),
            onErrorContainer: Color(0xFFFFDAD6),
            surface: _superficieOscura,
            onSurface: _textoOscuro,
            onSurfaceVariant: _textoOscuroSecundario,
            surfaceContainerLowest: _fondoOscuro,
            surfaceContainerLow: _superficieOscura,
            surfaceContainer: _superficieOscuraAlta,
            surfaceContainerHigh: Color(0xFF272C3C),
            surfaceContainerHighest: Color(0xFF2E3344),
            outline: Color(0xFF8B90A3),
            outlineVariant: _bordeOscuro,
            inversePrimary: _primario,
          )
        : const ColorScheme.light(
            primary: _primario,
            onPrimary: Colors.white,
            primaryContainer: _primarioContenedor,
            onPrimaryContainer: _primario,
            secondary: _secundario,
            onSecondary: Colors.white,
            secondaryContainer: Color(0xFF8FEEFC),
            onSecondaryContainer: Color(0xFF00363C),
            tertiary: Color(0xFF2E7D32),
            onTertiary: Colors.white,
            error: _error,
            onError: Colors.white,
            errorContainer: Color(0xFFFFDAD6),
            onErrorContainer: Color(0xFF93000A),
            surface: _superficie,
            onSurface: _textoPrincipal,
            onSurfaceVariant: _textoSecundario,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: _superficieTenue,
            surfaceContainer: Color(0xFFEDEEF2),
            surfaceContainerHigh: Color(0xFFE7E8EC),
            surfaceContainerHighest: Color(0xFFE1E2E6),
            outline: Color(0xFF767683),
            outlineVariant: _borde,
            inversePrimary: Color(0xFFBDC2FF),
          );

    final fondoPagina = esOscuro ? _fondoOscuro : _fondo;
    final colorBorde = esOscuro ? _bordeOscuro : _borde;

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: fondoPagina,
      canvasColor: fondoPagina,
      fontFamily: 'Inter',
      textTheme: _tipografia(esquema),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      extensions: [
        esOscuro ? ColoresSemanticos.oscuro : ColoresSemanticos.claro,
      ],

      appBarTheme: AppBarTheme(
        backgroundColor: esOscuro ? _superficieOscura : Colors.white,
        foregroundColor: esquema.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: colorBorde)),
        titleTextStyle: _estilo(20, 600, esquema.onSurface),
      ),

      // Tarjetas: blancas, borde fino, sin tinte de elevación M3. La sombra
      // ambiental la ponen los widgets con AppTheme.sombraTarjeta.
      cardTheme: CardThemeData(
        color: esOscuro ? _superficieOscura : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioTarjeta),
          side: BorderSide(color: colorBorde),
        ),
      ),

      // Inputs planos con borde: enfatizan la naturaleza de "herramienta".
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: esOscuro ? _superficieOscuraAlta : Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: _borde12(colorBorde),
        enabledBorder: _borde12(colorBorde),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radioControl),
          borderSide: BorderSide(color: esquema.primary, width: 2),
        ),
        errorBorder: _borde12(esquema.error),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radioControl),
          borderSide: BorderSide(color: esquema.error, width: 2),
        ),
        labelStyle: _estilo(14, 400, esquema.onSurfaceVariant),
        floatingLabelStyle: _estilo(13, 500, esquema.primary),
        hintStyle: _estilo(14, 400, esquema.outline),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radioControl),
          ),
          textStyle: _estilo(14, 600, null),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: colorBorde),
          foregroundColor: esquema.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radioControl),
          ),
          textStyle: _estilo(14, 500, null),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: esquema.secondary,
          textStyle: _estilo(14, 500, null),
        ),
      ),

      // Por defecto M3 pinta el segmento activo con secondaryContainer, que en
      // esta paleta es un cian casi fluorescente: gritaba más que la marca y en
      // el diálogo de movimientos chocaba con el rojo que significa "salida".
      // Seleccionado = índigo sólido, igual que la píldora del menú lateral.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, 44),
          selectedBackgroundColor: esquema.primary,
          selectedForegroundColor: esquema.onPrimary,
          foregroundColor: esquema.onSurfaceVariant,
          side: BorderSide(color: colorBorde),
          textStyle: _estilo(14, 500, null),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: esquema.primary,
        foregroundColor: esquema.onPrimary,
        elevation: 3,
        extendedTextStyle: _estilo(14, 600, null),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioTarjeta),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: esOscuro ? _superficieOscuraAlta : Colors.white,
        side: BorderSide(color: colorBorde),
        labelStyle: _estilo(13, 500, esquema.onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioChip),
        ),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: esOscuro ? _superficieOscura : Colors.white,
        indicatorColor: esquema.primary,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioControl),
        ),
        selectedIconTheme: IconThemeData(color: esquema.onPrimary, size: 22),
        unselectedIconTheme:
            IconThemeData(color: esquema.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: _estilo(13, 600, esquema.primary),
        unselectedLabelTextStyle: _estilo(13, 400, esquema.onSurfaceVariant),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: esOscuro ? _superficieOscura : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: esquema.primaryContainer,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? _estilo(12, 600, esquema.primary)
              : _estilo(12, 400, esquema.onSurfaceVariant),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (estados) => IconThemeData(
            size: 24,
            color: estados.contains(WidgetState.selected)
                ? esquema.primary
                : esquema.onSurfaceVariant,
          ),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: esOscuro ? _superficieOscura : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioTarjeta),
        ),
        titleTextStyle: _estilo(20, 600, esquema.onSurface),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioControl),
        ),
        contentTextStyle: _estilo(14, 500, null),
      ),

      dividerTheme: DividerThemeData(color: colorBorde, thickness: 1, space: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            esOscuro ? _superficieOscuraAlta : Colors.white,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radioControl),
            ),
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: esquema.primary,
        linearTrackColor: esOscuro ? _bordeOscuro : _borde,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected) ? Colors.white : null,
        ),
      ),
    );
  }

  static OutlineInputBorder _borde12(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radioControl),
        borderSide: BorderSide(color: color),
      );

  /// Inter es una fuente de **eje variable**: el peso se pide con
  /// FontVariation('wght'). Se envía también fontWeight para que cualquier
  /// motor sin soporte de ejes sintetice un peso aproximado.
  static TextStyle _estilo(double tam, int peso, Color? color,
      {double? alto, double? espaciado}) {
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: tam,
      height: alto,
      letterSpacing: espaciado,
      color: color,
      fontWeight: FontWeight.values[(peso ~/ 100) - 1],
      fontVariations: [FontVariation('wght', peso.toDouble())],
    );
  }

  /// Escala tipográfica del brief (headline 600 / cuerpo 400 / label 500).
  static TextTheme _tipografia(ColorScheme e) {
    final principal = e.onSurface;
    final secundario = e.onSurfaceVariant;
    return TextTheme(
      displaySmall: _estilo(32, 600, principal, alto: 1.25, espaciado: -0.64),
      headlineMedium: _estilo(28, 600, principal, alto: 1.25, espaciado: -0.5),
      headlineSmall: _estilo(24, 600, principal, alto: 1.33, espaciado: -0.24),
      titleLarge: _estilo(20, 600, principal, alto: 1.4),
      titleMedium: _estilo(16, 600, principal, alto: 1.5),
      titleSmall: _estilo(14, 600, principal, alto: 1.43),
      bodyLarge: _estilo(16, 400, principal, alto: 1.5),
      bodyMedium: _estilo(14, 400, principal, alto: 1.43),
      bodySmall: _estilo(13, 400, secundario, alto: 1.38),
      labelLarge: _estilo(14, 500, principal),
      labelMedium: _estilo(12, 500, secundario, espaciado: 0.6),
      labelSmall: _estilo(11, 500, secundario, espaciado: 0.5),
    );
  }

  /// Cifras tabulares: obligatorio en stock, cantidades y fechas para que las
  /// columnas numéricas alineen (regla del sistema de diseño).
  static TextStyle tabular(TextStyle base) =>
      base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
