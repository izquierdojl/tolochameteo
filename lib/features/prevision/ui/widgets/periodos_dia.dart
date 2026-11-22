import '../../../../core/models/prevision.dart';

class PeriodoDia {
  const PeriodoDia({
    required this.periodo,
    this.codigoCielo = '',
    this.descripcionCielo = '',
    this.probabilidadPrecipitacion,
    this.vientoDireccion = '',
    this.vientoVelocidad,
    this.racha,
    this.cotaNieve,
  });

  final String periodo;
  final String codigoCielo;
  final String descripcionCielo;
  final double? probabilidadPrecipitacion;
  final String vientoDireccion;
  final double? vientoVelocidad;
  final double? racha;
  final double? cotaNieve;

  String get etiqueta => periodo == '00-24' ? 'Todo el día' : '$periodo h';

  bool get tieneViento => vientoVelocidad != null || vientoDireccion.isNotEmpty;
}

List<PeriodoDia> periodosVisibles(DiaPrevision dia) {
  final disponibles =
      <String>{
            ...dia.estadoCielo.map((periodo) => periodo.periodo),
            ...dia.probPrecipitacion.map((periodo) => periodo.periodo),
            ...dia.viento.map((periodo) => periodo.periodo),
            ...dia.rachaMax.map((periodo) => periodo.periodo),
            ...dia.cotaNieve.map((periodo) => periodo.periodo),
          }
          .where((periodo) => periodo.isNotEmpty && _tieneDatos(dia, periodo))
          .toList()
        ..sort((a, b) => _ordenPeriodo(a).compareTo(_ordenPeriodo(b)));

  final preferidos = [
    for (final periodo in const ['00-12', '12-24'])
      if (disponibles.contains(periodo)) periodo,
  ];
  if (preferidos.isNotEmpty) {
    return [for (final periodo in preferidos) _construir(dia, periodo)];
  }
  if (disponibles.contains('00-24')) {
    return [_construir(dia, '00-24')];
  }
  if (disponibles.isEmpty) return const [];
  return [for (final periodo in disponibles.take(2)) _construir(dia, periodo)];
}

PeriodoDia _construir(DiaPrevision dia, String periodo) {
  final cielo = _buscarValor(dia.estadoCielo, periodo);
  final probabilidad = _buscarValor(dia.probPrecipitacion, periodo);
  final viento = _buscarViento(dia.viento, periodo);
  final racha = _buscarValor(dia.rachaMax, periodo);
  final cota = _buscarValor(dia.cotaNieve, periodo);

  return PeriodoDia(
    periodo: periodo,
    codigoCielo: cielo?.valor?.toInt().toString() ?? '',
    descripcionCielo: cielo?.descripcion ?? '',
    probabilidadPrecipitacion: probabilidad?.valor,
    vientoDireccion: viento?.direccion ?? '',
    vientoVelocidad: viento?.velocidad,
    racha: racha?.valor,
    cotaNieve: cota?.valor,
  );
}

PeriodoValor? _buscarValor(List<PeriodoValor> valores, String periodo) {
  for (final valor in valores) {
    if (valor.periodo == periodo) return valor;
  }
  return null;
}

PeriodoViento? _buscarViento(List<PeriodoViento> valores, String periodo) {
  for (final valor in valores) {
    if (valor.periodo == periodo) return valor;
  }
  return null;
}

bool _tieneDatos(DiaPrevision dia, String periodo) {
  final cielo = _buscarValor(dia.estadoCielo, periodo);
  final probabilidad = _buscarValor(dia.probPrecipitacion, periodo);
  final viento = _buscarViento(dia.viento, periodo);
  final racha = _buscarValor(dia.rachaMax, periodo);
  final cota = _buscarValor(dia.cotaNieve, periodo);

  return (cielo?.descripcion ?? '').isNotEmpty ||
      (cielo?.valor ?? 0) != 0 ||
      probabilidad?.valor != null ||
      (viento?.direccion ?? '').isNotEmpty ||
      viento?.velocidad != null ||
      racha?.valor != null ||
      cota?.valor != null;
}

int _ordenPeriodo(String periodo) {
  if (periodo == '00-24') return -1;
  final inicio = int.tryParse(periodo.split('-').first);
  return inicio ?? 999;
}
