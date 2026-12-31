import '../models/prevision.dart';

DateTime _ultimoDomingo(DateTime dia, int mes) {
  final ultimoDia = DateTime.utc(dia.year, mes, 31);
  final domingo = ultimoDia.subtract(Duration(days: ultimoDia.weekday % 7));
  return DateTime.utc(domingo.year, domingo.month, domingo.day, 1);
}

bool _esCanarias(String idMunicipio) {
  final id = idMunicipio.trim().padLeft(5, '0');
  final provincia = id.substring(0, 2);
  return provincia == '35' || provincia == '38';
}

bool _horarioDeVerano(DateTime utc) {
  final inicio = _ultimoDomingo(utc, 3);
  final fin = _ultimoDomingo(utc, 10);
  return !utc.isBefore(inicio) && utc.isBefore(fin);
}

DateTime horaOficial(DateTime instante, String idMunicipio) {
  final utc = instante.toUtc();
  final desplazamiento =
      (_esCanarias(idMunicipio) ? 0 : 1) + (_horarioDeVerano(utc) ? 1 : 0);
  final local = utc.add(Duration(hours: desplazamiento));
  return DateTime(
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
    local.second,
    local.millisecond,
    local.microsecond,
  );
}

HoraPrevision? seleccionarHoraActual(
  List<HoraPrevision> horas,
  DateTime instante,
  String idMunicipio,
) {
  final hora = horaOficial(instante, idMunicipio);
  for (final prevision in horas) {
    final fechaHora = prevision.fechaHora;
    if (fechaHora.year == hora.year &&
        fechaHora.month == hora.month &&
        fechaHora.day == hora.day &&
        fechaHora.hour == hora.hour) {
      return prevision;
    }
  }
  return null;
}
