import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';

/// Render estándar de un AsyncValue: spinner, error con reintento, o datos.
/// Sustituye el trío manual isLoading/error/data del código legacy.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.valor,
    required this.datos,
    this.alReintentar,
  });

  final AsyncValue<T> valor;
  final Widget Function(T) datos;
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) {
    return valor.when(
      data: datos,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 40, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(mensajeDeError(e), textAlign: TextAlign.center),
            ),
            if (alReintentar != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: alReintentar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Snackbar de error uniforme.
void mostrarError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(mensajeDeError(error)),
      backgroundColor: Theme.of(context).colorScheme.error,
    ),
  );
}

void mostrarExito(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
}

/// Aviso no-error (p. ej. "quedó bajo mínimo"): informa sin alarmar, pero
/// se distingue del éxito neutro.
void mostrarAviso(BuildContext context, String mensaje) {
  final colores = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(mensaje, style: TextStyle(color: colores.onTertiaryContainer)),
      backgroundColor: colores.tertiaryContainer,
    ),
  );
}
