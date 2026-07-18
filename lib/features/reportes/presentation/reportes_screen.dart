import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formato.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/ui.dart';
import '../../insumos/data/insumos_repo.dart';
import '../../movimientos/data/movimientos_repo.dart';
import '../../movimientos/domain/movimiento.dart';
import '../data/exportador.dart';

enum _TipoReporte { inventario, bajoStock, movimientos }

extension on _TipoReporte {
  String get etiqueta => switch (this) {
    _TipoReporte.inventario => 'Inventario actual',
    _TipoReporte.bajoStock => 'Insumos bajo stock',
    _TipoReporte.movimientos => 'Movimientos por rango de fechas',
  };
}

class ReportesScreen extends ConsumerStatefulWidget {
  const ReportesScreen({super.key});

  @override
  ConsumerState<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends ConsumerState<ReportesScreen> {
  _TipoReporte _tipo = _TipoReporte.inventario;
  DateTimeRange? _rango;
  bool _generando = false;

  Future<DatosReporte> _construirDatos() async {
    switch (_tipo) {
      case _TipoReporte.inventario:
        final insumos = await ref.read(insumosRepoProvider).listar();
        return DatosReporte(
          titulo: 'Inventario actual — San José',
          columnas: const [
            'Insumo',
            'Descripción',
            'Unidad',
            'Stock',
            'Mínimo',
            'Proveedor',
          ],
          filas: [
            for (final i in insumos)
              [
                i.nombre,
                i.descripcion ?? '',
                i.unidad ?? '',
                '${i.stock}',
                '${i.stockMinimo}',
                i.proveedorNombre ?? '',
              ],
          ],
        );
      case _TipoReporte.bajoStock:
        final insumos = await ref.read(insumosRepoProvider).bajoStock();
        return DatosReporte(
          titulo: 'Insumos bajo stock — San José',
          columnas: const ['Insumo', 'Stock', 'Mínimo', 'Proveedor'],
          filas: [
            for (final i in insumos)
              [
                i.nombre,
                '${i.stock}',
                '${i.stockMinimo}',
                i.proveedorNombre ?? '',
              ],
          ],
        );
      case _TipoReporte.movimientos:
        final rango =
            _rango ??
            DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 30)),
              end: DateTime.now(),
            );
        final utc = rangoLocalAUtc(rango.start, rango.end);
        final movs = await ref
            .read(movimientosRepoProvider)
            .listar(
              FiltroMovimientos(
                desdeUtc: utc.desdeUtc,
                hastaUtc: utc.hastaUtc,
                limite: 5000,
              ),
            );
        return DatosReporte(
          titulo:
              'Movimientos ${fechaCorta(utc.desdeUtc)} — '
              '${fechaCorta(utc.hastaUtc)} — San José',
          columnas: const [
            'Fecha',
            'Tipo',
            'Insumo',
            'Cantidad',
            'Área',
            'Usuario',
            'Obs.',
          ],
          filas: [
            for (final m in movs)
              [
                fechaHora(m.fechaUtc),
                m.tipo.etiqueta,
                m.insumoNombre ?? '',
                '${m.cantidad}',
                m.areaNombre ?? '',
                m.usuarioNombre ?? '',
                m.observaciones ?? '',
              ],
          ],
        );
    }
  }

  Future<void> _exportar({required bool comoPdf}) async {
    setState(() => _generando = true);
    try {
      final datos = await _construirDatos();
      if (datos.filas.isEmpty) {
        if (mounted) {
          mostrarExito(context, 'No hay datos para ese reporte.');
        }
        return;
      }
      final marca = DateTime.now();
      final nombre =
          'reporte_${_tipo.name}_'
          '${marca.year}${marca.month.toString().padLeft(2, '0')}'
          '${marca.day.toString().padLeft(2, '0')}';
      if (comoPdf) {
        await descargarArchivo(
          nombreBase: nombre,
          bytes: await generarPdf(datos),
          extension: 'pdf',
          mime: MimeType.pdf,
        );
      } else {
        await descargarArchivo(
          nombreBase: nombre,
          bytes: generarCsv(datos),
          extension: 'csv',
          mime: MimeType.csv,
        );
      }
      if (mounted) mostrarExito(context, 'Reporte descargado.');
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        ContenidoPagina(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const EncabezadoPagina(
                titulo: 'Reportes',
                subtitulo:
                    'Descarga el inventario o el historial en PDF o Excel.',
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: TarjetaApp(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Qué quieres exportar',
                        style: tema.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      RadioGroup<_TipoReporte>(
                        groupValue: _tipo,
                        onChanged: (v) => setState(() => _tipo = v!),
                        child: Column(
                          children: [
                            for (final tipo in _TipoReporte.values)
                              RadioListTile<_TipoReporte>(
                                title: Text(tipo.etiqueta),
                                value: tipo,
                                contentPadding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ),
                      if (_tipo == _TipoReporte.movimientos) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.date_range, size: 20),
                          label: Text(
                            _rango == null
                                ? 'Últimos 30 días (cambiar)'
                                : '${fechaCorta(_rango!.start.toUtc())} — '
                                    '${fechaCorta(_rango!.end.toUtc())}',
                          ),
                          onPressed: () async {
                            final rango = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                              initialDateRange: _rango,
                            );
                            if (rango != null) setState(() => _rango = rango);
                          },
                        ),
                      ],
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed:
                                  _generando
                                      ? null
                                      : () => _exportar(comoPdf: true),
                              icon: const Icon(Icons.picture_as_pdf, size: 20),
                              label: const Text('PDF'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            // Contorno y no relleno tonal: el relleno secundario salía
                            // en cian brillante y competía con el índigo de la marca.
                            child: OutlinedButton.icon(
                              onPressed:
                                  _generando
                                      ? null
                                      : () => _exportar(comoPdf: false),
                              icon: const Icon(Icons.table_chart, size: 20),
                              label: const Text('CSV (Excel)'),
                            ),
                          ),
                        ],
                      ),
                      if (_generando) ...[
                        const SizedBox(height: 16),
                        const LinearProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
