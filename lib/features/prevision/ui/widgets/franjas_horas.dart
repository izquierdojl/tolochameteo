import 'dart:math' as math;

import '../../../../core/models/prevision.dart';

class FranjaHoras {
  const FranjaHoras({
    required this.dia,
    required this.inicio,
    required this.horas,
  });

  final DateTime dia;
  final int inicio;
  final List<HoraPrevision> horas;

  int get fin => inicio + 6;

  String get clave => 'franja-${dia.year}-${dia.month}-${dia.day}-$inicio';

  String get etiqueta {
    final desde = inicio.toString().padLeft(2, '0');
    final hasta = (fin == 24 ? 24 : fin).toString().padLeft(2, '0');
    return '$desde–$hasta h';
  }

  String get nombre => switch (inicio) {
    0 => 'Madrugada',
    6 => 'Mañana',
    12 => 'Tarde',
    _ => 'Noche',
  };

  HoraPrevision get representativa => horas[horas.length ~/ 2];

  double? get temperaturaMin =>
      _extremo(horas.map((hora) => hora.temperatura), math.min);

  double? get temperaturaMax =>
      _extremo(horas.map((hora) => hora.temperatura), math.max);

  double? get precipitacion {
    final valores = horas
        .map((hora) => hora.precipitacion)
        .whereType<double>()
        .toList();
    if (valores.isEmpty) return null;
    return valores.reduce((a, b) => a + b);
  }

  double? get rachaMaxima =>
      _extremo(horas.map((hora) => hora.racha), math.max);
}

double? _extremo(
  Iterable<double?> valores,
  double Function(double, double) combinar,
) {
  final presentes = valores.whereType<double>().toList();
  if (presentes.isEmpty) return null;
  return presentes.reduce(combinar);
}

List<FranjaHoras> agruparEnFranjas(List<HoraPrevision> horas) {
  final franjas = <FranjaHoras>[];
  var actual = <HoraPrevision>[];
  DateTime? dia;
  int? inicio;

  void cerrar() {
    final diaCierre = dia;
    final inicioCierre = inicio;
    if (actual.isNotEmpty && diaCierre != null && inicioCierre != null) {
      franjas.add(
        FranjaHoras(dia: diaCierre, inicio: inicioCierre, horas: actual),
      );
    }
    actual = <HoraPrevision>[];
  }

  for (final hora in horas) {
    final fecha = hora.fechaHora;
    final diaHora = DateTime(fecha.year, fecha.month, fecha.day);
    final inicioHora = (fecha.hour ~/ 6) * 6;
    if (dia != diaHora || inicio != inicioHora) {
      cerrar();
      dia = diaHora;
      inicio = inicioHora;
    }
    actual.add(hora);
  }
  cerrar();
  return franjas;
}
