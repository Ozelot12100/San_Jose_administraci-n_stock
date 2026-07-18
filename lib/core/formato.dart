import 'package:intl/intl.dart';

/// Formatos de fecha/número en español. Las fechas llegan en UTC desde la BD
/// y SIEMPRE se muestran convertidas a hora local del dispositivo.
final _fechaCorta = DateFormat('dd/MM/yyyy', 'es');
final _fechaHora = DateFormat('dd/MM/yyyy HH:mm', 'es');

String fechaCorta(DateTime utc) => _fechaCorta.format(utc.toLocal());
String fechaHora(DateTime utc) => _fechaHora.format(utc.toLocal());

/// Rango [desde, hasta] local convertido a UTC para filtrar en la BD.
({DateTime desdeUtc, DateTime hastaUtc}) rangoLocalAUtc(
  DateTime desdeLocal,
  DateTime hastaLocal,
) {
  final desde = DateTime(desdeLocal.year, desdeLocal.month, desdeLocal.day);
  final hasta =
      DateTime(hastaLocal.year, hastaLocal.month, hastaLocal.day, 23, 59, 59);
  return (desdeUtc: desde.toUtc(), hastaUtc: hasta.toUtc());
}
