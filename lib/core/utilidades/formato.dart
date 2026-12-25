import 'package:intl/intl.dart';

final NumberFormat _numero = NumberFormat('#,##0.#', 'es_ES');

String capitalizar(String texto) {
  if (texto.isEmpty) return texto;
  return texto[0].toUpperCase() + texto.substring(1);
}

String formatearFechaCorta(DateTime fecha) =>
    capitalizar(DateFormat('EEE d MMM', 'es_ES').format(fecha));

String formatearFechaLarga(DateTime fecha) =>
    capitalizar(DateFormat('EEEE, d MMMM', 'es_ES').format(fecha));

String formatearDiaSemana(DateTime fecha) =>
    capitalizar(DateFormat('EEEE', 'es_ES').format(fecha));

String formatearDiaCorto(DateTime fecha) =>
    capitalizar(DateFormat('EEE d', 'es_ES').format(fecha));

String formatearDiaMesCorto(DateTime fecha) =>
    DateFormat('d MMM', 'es_ES').format(fecha);

String formatearDiaMes(DateTime fecha) =>
    DateFormat("d 'de' MMMM", 'es_ES').format(fecha);

String formatearRangoDias(DateTime desde, DateTime hasta) {
  var inicio = DateTime(desde.year, desde.month, desde.day);
  var fin = DateTime(hasta.year, hasta.month, hasta.day);
  if (inicio.isAfter(fin)) {
    final intercambio = inicio;
    inicio = fin;
    fin = intercambio;
  }

  final diaInicio = DateFormat('EEEE d', 'es_ES').format(inicio);
  final diaFin = DateFormat('EEEE d', 'es_ES').format(fin);
  final mesInicio = DateFormat('MMMM', 'es_ES').format(inicio);
  final mesFin = DateFormat('MMMM', 'es_ES').format(fin);

  if (inicio.year == fin.year &&
      inicio.month == fin.month &&
      inicio.day == fin.day) {
    return 'El $diaInicio de $mesInicio';
  }
  if (inicio.year == fin.year && inicio.month == fin.month) {
    return 'Del $diaInicio al $diaFin de $mesFin';
  }
  if (inicio.year == fin.year) {
    return 'Del $diaInicio de $mesInicio al $diaFin de $mesFin';
  }
  return 'Del $diaInicio de $mesInicio de ${inicio.year} '
      'al $diaFin de $mesFin de ${fin.year}';
}

String formatearHora(DateTime fecha) =>
    DateFormat('HH:mm', 'es_ES').format(fecha);

String formatearHoraCorta(int hora) => '${hora.toString().padLeft(2, '0')}:00';

bool esMismoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatearDiaRelativo(DateTime fecha, {DateTime? referencia}) {
  final hoy = referencia ?? DateTime.now();
  final manana = DateTime(hoy.year, hoy.month, hoy.day + 1);
  final ayer = DateTime(hoy.year, hoy.month, hoy.day - 1);
  final patron = fecha.year == hoy.year
      ? "EEEE d 'de' MMMM"
      : "EEEE d 'de' MMMM 'de' y";
  final dia = DateFormat(patron, 'es_ES').format(fecha);
  if (esMismoDia(fecha, hoy)) return 'Hoy, $dia';
  if (esMismoDia(fecha, manana)) return 'Mañana, $dia';
  if (esMismoDia(fecha, ayer)) return 'Ayer, $dia';
  return capitalizar(dia);
}

String formatearHoraConDia(DateTime fecha, {DateTime? referencia}) {
  final hoy = referencia ?? DateTime.now();
  final manana = DateTime(hoy.year, hoy.month, hoy.day + 1);
  final ayer = DateTime(hoy.year, hoy.month, hoy.day - 1);
  if (esMismoDia(fecha, hoy)) return 'Hoy ${formatearHora(fecha)}';
  if (esMismoDia(fecha, manana)) return 'Mañana ${formatearHora(fecha)}';
  if (esMismoDia(fecha, ayer)) return 'Ayer ${formatearHora(fecha)}';
  return '${formatearDiaCorto(fecha)}, ${formatearHora(fecha)}';
}

String formatearRangoAviso(DateTime inicio, DateTime fin) {
  final desde = inicio.toLocal();
  final hasta = fin.toLocal();
  if (esMismoDia(desde, hasta)) {
    return '${formatearHoraConDia(desde)} – ${formatearHora(hasta)}';
  }
  return '${formatearHoraConDia(desde)} – ${formatearHoraConDia(hasta)}';
}

String formatearTamano(int bytes) => '${_numero.format(bytes / 1000000)} MB';

String formatearTemperatura(double? valor) {
  if (valor == null) return '—';
  final redondeado = valor.round();
  return '$redondeado°';
}

String formatearTemperaturaDecimal(double? valor) {
  if (valor == null) return '—';
  return '${_numero.format(valor)}°';
}

String formatearHumedad(double? valor) {
  if (valor == null) return '—';
  return '${valor.round()} %';
}

String formatearProbabilidad(double? valor) {
  if (valor == null) return '—';
  return '${valor.round()} %';
}

String formatearPrecipitacion(double? valor) {
  if (valor == null) return '—';
  if (valor == 0) return '0,0 mm';
  return '${_numero.format(valor)} mm';
}

String formatearViento(double? velocidad, {String direccion = ''}) {
  final texto = velocidad == null ? '—' : '${_numero.format(velocidad)} km/h';
  if (direccion.isEmpty) return texto;
  return '$direccion $texto';
}

String formatearVelocidadCorta(double? valor) {
  if (valor == null) return '—';
  return _numero.format(valor);
}

String formatearRacha(double? valor) {
  if (valor == null) return '—';
  return '${_numero.format(valor)} km/h';
}

String formatearVelocidadMs(double? valor) {
  if (valor == null) return '—';
  return '${_numero.format(valor)} m/s';
}

String formatearCota(double? valor) {
  if (valor == null) return '—';
  return '${_numero.format(valor)} m';
}

String formatearDistancia(double kilometros) {
  if (kilometros < 1) return 'a ${(kilometros * 1000).round()} m';
  return 'a ${_numero.format(kilometros)} km';
}

String formatearDireccionGrados(double? grados) {
  if (grados == null) return '';
  const direcciones = [
    'N',
    'NNE',
    'NE',
    'ENE',
    'E',
    'ESE',
    'SE',
    'SSE',
    'S',
    'SSO',
    'SO',
    'OSO',
    'O',
    'ONO',
    'NO',
    'NNO',
  ];
  final indice = ((grados % 360) / 22.5).round() % 16;
  return direcciones[indice];
}

double? gradosDesdeRumbo(String rumbo) {
  final texto = rumbo.trim().toUpperCase();
  if (texto.isEmpty ||
      texto == 'C' ||
      texto == 'CALMA' ||
      texto == '—' ||
      texto == '-') {
    return null;
  }

  final numero = double.tryParse(texto.replaceAll(',', '.'));
  if (numero != null) return numero % 360;

  const rumbos = <String, double>{
    'N': 0,
    'NNE': 22.5,
    'NE': 45,
    'ENE': 67.5,
    'E': 90,
    'ESE': 112.5,
    'SE': 135,
    'SSE': 157.5,
    'S': 180,
    'SSO': 202.5,
    'SO': 225,
    'OSO': 247.5,
    'O': 270,
    'ONO': 292.5,
    'NO': 315,
    'NNO': 337.5,
    'SSW': 202.5,
    'SW': 225,
    'WSW': 247.5,
    'W': 270,
    'WNW': 292.5,
    'NW': 315,
    'NNW': 337.5,
  };
  return rumbos[texto];
}

double anguloFlechaViento(double grados) => (grados + 180) % 360;

String formatearActualizado(DateTime? fecha) {
  if (fecha == null) return 'Sin fecha de actualización';
  final diferencia = DateTime.now().difference(fecha);
  if (diferencia.inMinutes < 1) return 'Actualizado ahora mismo';
  if (diferencia.inMinutes < 60) {
    return 'Actualizado hace ${diferencia.inMinutes} min';
  }
  if (diferencia.inHours < 24) {
    return 'Actualizado hace ${diferencia.inHours} h';
  }
  return 'Actualizado el ${formatearFechaCorta(fecha)} a las ${formatearHora(fecha)}';
}

String formatearHoraDato(DateTime fecha) {
  final hoy = DateTime.now();
  final ayer = DateTime(hoy.year, hoy.month, hoy.day - 1);
  if (esMismoDia(fecha, hoy)) {
    return 'Hoy ${formatearHora(fecha)}';
  }
  if (esMismoDia(fecha, ayer)) {
    return 'Ayer ${formatearHora(fecha)}';
  }
  return '${formatearFechaCorta(fecha)} ${formatearHora(fecha)}';
}
