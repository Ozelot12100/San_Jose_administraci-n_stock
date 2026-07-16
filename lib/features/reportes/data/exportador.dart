import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/formato.dart';

/// Datos tabulares de un reporte, agnósticos del formato de salida.
class DatosReporte {
  const DatosReporte({
    required this.titulo,
    required this.columnas,
    required this.filas,
  });

  final String titulo;
  final List<String> columnas;
  final List<List<String>> filas;
}

/// Neutraliza inyección de fórmulas en CSV (=cmd, +, -, @, tab/CR iniciales):
/// Excel/Sheets ejecutarían la celda como fórmula al abrir el archivo.
/// Prefijar con comilla simple la vuelve texto inerte.
String sanitizarCeldaCsv(String valor) {
  if (valor.isEmpty) return valor;
  const peligrosos = ['=', '+', '-', '@', '\t', '\r'];
  return peligrosos.contains(valor[0]) ? "'$valor" : valor;
}

Uint8List generarCsv(DatosReporte datos) {
  final tabla = [
    datos.columnas.map(sanitizarCeldaCsv).toList(),
    for (final fila in datos.filas) fila.map(sanitizarCeldaCsv).toList(),
  ];
  final csv = const ListToCsvConverter().convert(tabla);
  // BOM UTF-8 para que Excel en Windows detecte acentos correctamente.
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);
}

/// Inter empaquetada, la misma fuente de la app.
///
/// Con las fuentes estándar del PDF (Helvetica) todo lo que cae fuera de
/// Latin-1 sale como un cuadrito: la raya larga del título aparecía así en el
/// reporte. Incrustar la fuente lo arregla de raíz —también para cualquier
/// nombre de insumo con un carácter raro— y de paso el PDF que imprime la
/// clínica sale con la tipografía de la marca.
///
/// Es una fuente de eje variable, así que el PDF usa su instancia por defecto
/// (peso 400) y no hay negrita real. Por eso la jerarquía del documento se
/// apoya en el tamaño y el color, no en `FontWeight.bold`.
pw.Font? _interCache;

Future<pw.Font> _interPdf() async =>
    _interCache ??= pw.Font.ttf(
      await rootBundle.load('assets/fonts/Inter-Variable.ttf'),
    );

Future<Uint8List> generarPdf(DatosReporte datos) async {
  final inter = await _interPdf();
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: inter, bold: inter, italic: inter),
  );
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(28),
      header:
          (ctx) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                datos.titulo,
                style: pw.TextStyle(fontSize: 18, color: PdfColors.indigo900),
              ),
              pw.Text(
                'Generado: ${fechaHora(DateTime.now().toUtc())}',
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 10),
            ],
          ),
      footer:
          (ctx) => pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
          ),
      build:
          (_) => [
            pw.TableHelper.fromTextArray(
              headers: datos.columnas,
              data: datos.filas,
              headerStyle: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.indigo900,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              oddRowDecoration: const pw.BoxDecoration(
                color: PdfColors.grey100,
              ),
            ),
          ],
    ),
  );
  return doc.save();
}

/// Descarga multiplataforma (en web dispara la descarga del navegador).
Future<void> descargarArchivo({
  required String nombreBase,
  required Uint8List bytes,
  required String extension,
  required MimeType mime,
}) {
  return FileSaver.instance.saveFile(
    name: nombreBase,
    bytes: bytes,
    ext: extension,
    mimeType: mime,
  );
}
