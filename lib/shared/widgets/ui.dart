import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Ancho a partir del cual se considera pantalla "de escritorio".
const double kAnchoEscritorio = 900;

bool esEscritorio(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kAnchoEscritorio;

/// Etiqueta siempre visible sobre el campo. El sistema de diseño lo exige: con
/// la etiqueta flotante de Material, en cuanto escribes deja de verse qué te
/// estaban pidiendo, y aquí se capturan datos en tandas.
class CampoEtiquetado extends StatelessWidget {
  const CampoEtiquetado({super.key, required this.etiqueta, required this.child});
  final String etiqueta;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text(etiqueta, style: Theme.of(context).textTheme.labelMedium),
        ),
        child,
      ],
    );
  }
}

/// Tarjeta blanca con borde fino y sombra ambiental suave: el contenedor base
/// del sistema de diseño. Card por sí sola no lleva la sombra (elevation 0 en
/// el tema para evitar el tinte M3), así que la añade este envoltorio.
class TarjetaApp extends StatelessWidget {
  const TarjetaApp({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borde,
    this.acentoIzquierdo,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borde;

  /// Barra de color vertical al inicio de la tarjeta (alertas de stock).
  final Color? acentoIzquierdo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final radio = BorderRadius.circular(AppTheme.radioTarjeta);

    Widget contenido = Padding(
      padding: acentoIzquierdo == null
          ? padding
          : padding.add(const EdgeInsets.only(left: 5)),
      child: child,
    );
    if (acentoIzquierdo != null) {
      // Stack (no Row con stretch): el Stack toma su altura del contenido, así
      // la barra funciona dentro de Wrap/ListView, donde la altura no está
      // acotada y un stretch reventaría el layout.
      contenido = Stack(
        children: [
          contenido,
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: acentoIzquierdo!),
          ),
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radio,
        boxShadow: AppTheme.sombraTarjeta,
      ),
      // Material lleva `shape` (borde + radio) y NO `borderRadius`: son
      // mutuamente excluyentes. El clip hace que la tinta del InkWell respete
      // las esquinas redondeadas.
      child: Material(
        color: color ?? tema.cardTheme.color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radio,
          side: BorderSide(color: borde ?? tema.colorScheme.outlineVariant),
        ),
        child: onTap == null
            ? contenido
            : InkWell(onTap: onTap, child: contenido),
      ),
    );
  }
}

/// Encabezado de sección: título grande + subtítulo explicativo, con acciones
/// opcionales a la derecha. Da a cada pantalla la misma cabecera.
class EncabezadoPagina extends StatelessWidget {
  const EncabezadoPagina({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.acciones = const [],
  });

  final String titulo;
  final String? subtitulo;
  final List<Widget> acciones;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ancho = esEscritorio(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(ancho ? 0 : 4, 8, 0, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: ancho
                      ? tema.textTheme.displaySmall
                      : tema.textTheme.headlineSmall,
                ),
                if (subtitulo != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitulo!,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      )),
                ],
              ],
            ),
          ),
          ...acciones,
        ],
      ),
    );
  }
}

/// Marca de la clínica: escudo + nombre. Se usa en la barra lateral y el login.
class MarcaSanJose extends StatelessWidget {
  const MarcaSanJose({super.key, this.compacta = false});
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final escudo = Container(
      width: compacta ? 34 : 42,
      height: compacta ? 34 : 42,
      decoration: BoxDecoration(
        color: tema.colorScheme.primary,
        borderRadius: BorderRadius.circular(AppTheme.radioControl),
      ),
      child: Icon(Icons.add,
          color: tema.colorScheme.onPrimary, size: compacta ? 20 : 26),
    );
    if (compacta) return escudo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        escudo,
        const SizedBox(width: 12),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('San José',
                style: tema.textTheme.titleLarge
                    ?.copyWith(color: tema.colorScheme.primary)),
            Text('Gestión Clínica', style: tema.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}

/// Píldora de estado (stock, rol, tipo de movimiento): texto sobre contenedor
/// tintado. Nunca comunica solo por color: siempre lleva texto.
class ChipEstado extends StatelessWidget {
  const ChipEstado({
    super.key,
    required this.texto,
    required this.color,
    required this.fondo,
    this.icono,
  });

  final String texto;
  final Color color;
  final Color fondo;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(AppTheme.radioChip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: AppTheme.tabular(
              Theme.of(context).textTheme.labelLarge!.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contenedor de página: márgenes del brief (16 móvil / 48 escritorio) y ancho
/// máximo para que en monitores anchos el contenido no se estire sin fin.
class ContenidoPagina extends StatelessWidget {
  const ContenidoPagina({super.key, required this.child, this.anchoMaximo = 1200});
  final Widget child;
  final double anchoMaximo;

  @override
  Widget build(BuildContext context) {
    final margen = esEscritorio(context) ? 48.0 : 16.0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoMaximo),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: margen, vertical: 16),
          child: child,
        ),
      ),
    );
  }
}
