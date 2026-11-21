class Observacion {
  const Observacion({
    required this.idema,
    required this.ubicacion,
    required this.fecha,
    this.latitud,
    this.longitud,
    this.altitud,
    this.temperatura,
    this.temperaturaMin,
    this.temperaturaMax,
    this.sensacion,
    this.humedad,
    this.presion,
    this.presionNivelMar,
    this.vientoVelocidad,
    this.vientoDireccion,
    this.rachaMax,
    this.precipitacion,
    this.nieve,
    this.visibilidad,
    this.insolacion,
  });

  final String idema;
  final String ubicacion;
  final DateTime fecha;
  final double? latitud;
  final double? longitud;
  final double? altitud;
  final double? temperatura;
  final double? temperaturaMin;
  final double? temperaturaMax;
  final double? sensacion;
  final double? humedad;
  final double? presion;
  final double? presionNivelMar;
  final double? vientoVelocidad;
  final double? vientoDireccion;
  final double? rachaMax;
  final double? precipitacion;
  final double? nieve;
  final double? visibilidad;
  final double? insolacion;

  factory Observacion.desdeJson(Map<String, dynamic> json) {
    double? numero(String clave) {
      final valor = json[clave];
      if (valor == null) return null;
      if (valor is num) return valor.toDouble();
      return double.tryParse(valor.toString().replaceAll(',', '.'));
    }

    return Observacion(
      idema: json['idema']?.toString() ?? '',
      ubicacion: json['ubi']?.toString() ?? '',
      fecha:
          DateTime.tryParse(json['fint']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      latitud: numero('lat'),
      longitud: numero('lon'),
      altitud: numero('alt'),
      temperatura: numero('ta'),
      temperaturaMin: numero('tamin'),
      temperaturaMax: numero('tamax'),
      sensacion: numero('tpr'),
      humedad: numero('hr'),
      presion: numero('pres'),
      presionNivelMar: numero('pres_nmar'),
      vientoVelocidad: numero('vv'),
      vientoDireccion: numero('dv'),
      rachaMax: numero('vmax'),
      precipitacion: numero('prec'),
      nieve: numero('nieve'),
      visibilidad: numero('vis'),
      insolacion: numero('tsol'),
    );
  }
}

class ObservacionDiaria {
  const ObservacionDiaria({
    required this.fecha,
    required this.indicativo,
    required this.nombre,
    required this.provincia,
    this.altitud,
    this.temperaturaMedia,
    this.temperaturaMin,
    this.temperaturaMax,
    this.horaTemperaturaMin,
    this.horaTemperaturaMax,
    this.precipitacion,
    this.vientoMedio,
    this.rachaMax,
    this.horaRachaMax,
    this.direccionViento,
    this.humedadMedia,
    this.humedadMax,
    this.humedadMin,
    this.insolacion,
    this.presionMax,
    this.presionMin,
  });

  final DateTime fecha;
  final String indicativo;
  final String nombre;
  final String provincia;
  final double? altitud;
  final double? temperaturaMedia;
  final double? temperaturaMin;
  final double? temperaturaMax;
  final String? horaTemperaturaMin;
  final String? horaTemperaturaMax;
  final double? precipitacion;
  final double? vientoMedio;
  final double? rachaMax;
  final String? horaRachaMax;
  final String? direccionViento;
  final double? humedadMedia;
  final double? humedadMax;
  final double? humedadMin;
  final double? insolacion;
  final double? presionMax;
  final double? presionMin;

  factory ObservacionDiaria.desdeJson(Map<String, dynamic> json) {
    double? numero(String clave) {
      final valor = json[clave];
      if (valor == null) return null;
      if (valor is num) return valor.toDouble();
      final texto = valor.toString().trim().replaceAll(',', '.');
      if (texto.isEmpty || texto == 'Ip' || texto == 'Acum') return null;
      return double.tryParse(texto);
    }

    return ObservacionDiaria(
      fecha:
          DateTime.tryParse(json['fecha']?.toString() ?? '') ?? DateTime.now(),
      indicativo: json['indicativo']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      provincia: json['provincia']?.toString() ?? '',
      altitud: numero('altitud'),
      temperaturaMedia: numero('tmed'),
      temperaturaMin: numero('tmin'),
      temperaturaMax: numero('tmax'),
      horaTemperaturaMin: json['horatmin']?.toString(),
      horaTemperaturaMax: json['horatmax']?.toString(),
      precipitacion: numero('prec'),
      vientoMedio: numero('velmedia'),
      rachaMax: numero('racha'),
      horaRachaMax: json['horaracha']?.toString(),
      direccionViento: json['dir']?.toString(),
      humedadMedia: numero('hrMedia'),
      humedadMax: numero('hrMax'),
      humedadMin: numero('hrMin'),
      insolacion: numero('sol'),
      presionMax: numero('presMax'),
      presionMin: numero('presMin'),
    );
  }
}
