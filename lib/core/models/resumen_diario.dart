class ResumenDiarioEstacion {
  const ResumenDiarioEstacion({required this.elaborado, required this.dias});

  final DateTime? elaborado;
  final List<ResumenDiarioDia> dias;
}

class ResumenDiarioDia {
  const ResumenDiarioDia({
    required this.fecha,
    this.temperaturaMedia,
    this.temperaturaMin,
    this.temperaturaMax,
    this.precipitacion,
    this.vientoMaximo,
    this.rachaMax,
    this.horaTemperaturaMin,
    this.horaTemperaturaMax,
    this.horaRachaMax,
  });

  final DateTime fecha;
  final double? temperaturaMedia;
  final double? temperaturaMin;
  final double? temperaturaMax;
  final double? precipitacion;
  final double? vientoMaximo;
  final double? rachaMax;
  final String? horaTemperaturaMin;
  final String? horaTemperaturaMax;
  final String? horaRachaMax;
}
