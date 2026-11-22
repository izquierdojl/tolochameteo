enum FuentePrevision { opendata, xmlPublico }

class PeriodoValor {
  const PeriodoValor({required this.periodo, this.valor, this.descripcion});

  final String periodo;
  final double? valor;
  final String? descripcion;
}

class PeriodoViento {
  const PeriodoViento({
    required this.periodo,
    required this.direccion,
    this.velocidad,
  });

  final String periodo;
  final String direccion;
  final double? velocidad;
}

class MuestraTemperatura {
  const MuestraTemperatura({required this.hora, this.valor});

  final int hora;
  final double? valor;
}

class DiaPrevision {
  const DiaPrevision({
    required this.fecha,
    this.probPrecipitacion = const [],
    this.cotaNieve = const [],
    this.estadoCielo = const [],
    this.viento = const [],
    this.rachaMax = const [],
    this.temperaturasHora = const [],
    this.sensacionesHora = const [],
    this.tempMax,
    this.tempMin,
    this.sensMax,
    this.sensMin,
    this.humedadMax,
    this.humedadMin,
    this.uvMax,
  });

  final DateTime fecha;
  final List<PeriodoValor> probPrecipitacion;
  final List<PeriodoValor> cotaNieve;
  final List<PeriodoValor> estadoCielo;
  final List<PeriodoViento> viento;
  final List<PeriodoValor> rachaMax;
  final List<MuestraTemperatura> temperaturasHora;
  final List<MuestraTemperatura> sensacionesHora;
  final double? tempMax;
  final double? tempMin;
  final double? sensMax;
  final double? sensMin;
  final int? humedadMax;
  final int? humedadMin;
  final int? uvMax;

  PeriodoValor? get cieloPrincipal => _mejorPeriodo(estadoCielo);
  String get descripcionCielo => cieloPrincipal?.descripcion ?? '';
  String get codigoCielo => cieloPrincipal?.valor?.toInt().toString() ?? '';

  int? get probabilidadPrecipitacion {
    final valores = probPrecipitacion
        .map((periodo) => periodo.valor)
        .whereType<double>()
        .toList();
    if (valores.isEmpty) return null;
    return valores.reduce((a, b) => a > b ? a : b).round();
  }

  double? get cotaNievePrincipal {
    final valores = cotaNieve
        .map((periodo) => periodo.valor)
        .whereType<double>()
        .toList();
    if (valores.isEmpty) return null;
    return valores.reduce((a, b) => a > b ? a : b);
  }

  double? get rachaMaxima {
    final valores = rachaMax
        .map((periodo) => periodo.valor)
        .whereType<double>()
        .toList();
    if (valores.isEmpty) return null;
    return valores.reduce((a, b) => a > b ? a : b);
  }

  PeriodoViento? get vientoPrincipal {
    for (final preferido in const ['00-24', '12-24', '00-12']) {
      for (final periodo in viento) {
        if (periodo.periodo == preferido &&
            (periodo.velocidad != null || periodo.direccion.isNotEmpty)) {
          return periodo;
        }
      }
    }
    for (final periodo in viento) {
      if (periodo.velocidad != null || periodo.direccion.isNotEmpty) {
        return periodo;
      }
    }
    return null;
  }

  static PeriodoValor? _mejorPeriodo(List<PeriodoValor> periodos) {
    for (final preferido in const ['00-24', '12-24', '00-12']) {
      for (final periodo in periodos) {
        if (periodo.periodo == preferido &&
            ((periodo.descripcion ?? '').isNotEmpty ||
                (periodo.valor ?? 0) != 0)) {
          return periodo;
        }
      }
    }
    for (final periodo in periodos) {
      if ((periodo.descripcion ?? '').isNotEmpty || (periodo.valor ?? 0) != 0) {
        return periodo;
      }
    }
    return periodos.isNotEmpty ? periodos.first : null;
  }
}

class HoraPrevision {
  const HoraPrevision({
    required this.fechaHora,
    this.codigoCielo = '',
    this.descripcionCielo = '',
    this.temperatura,
    this.sensacion,
    this.humedad,
    this.precipitacion,
    this.probPrecipitacion,
    this.probTormenta,
    this.nieve,
    this.probNieve,
    this.vientoDireccion = '',
    this.vientoVelocidad,
    this.racha,
  });

  final DateTime fechaHora;
  final String codigoCielo;
  final String descripcionCielo;
  final double? temperatura;
  final double? sensacion;
  final double? humedad;
  final double? precipitacion;
  final double? probPrecipitacion;
  final double? probTormenta;
  final double? nieve;
  final double? probNieve;
  final String vientoDireccion;
  final double? vientoVelocidad;
  final double? racha;

  int get hora => fechaHora.hour;
}

class PrevisionMunicipio {
  const PrevisionMunicipio({
    required this.id,
    required this.nombre,
    required this.provincia,
    required this.fuente,
    this.elaborado,
    this.dias = const [],
    this.horas = const [],
  });

  final String id;
  final String nombre;
  final String provincia;
  final FuentePrevision fuente;
  final DateTime? elaborado;
  final List<DiaPrevision> dias;
  final List<HoraPrevision> horas;

  bool get esHoraria => horas.isNotEmpty;
}
