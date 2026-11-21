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

String formatearHora(DateTime fecha) =>
    DateFormat('HH:mm', 'es_ES').format(fecha);

String formatearHoraCorta(int hora) => '${hora.toString().padLeft(2, '0')}:00';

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

String formatearRacha(double? valor) {
  if (valor == null) return '—';
  return '${_numero.format(valor)} km/h';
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
  final ayer = hoy.subtract(const Duration(days: 1));
  if (fecha.year == hoy.year &&
      fecha.month == hoy.month &&
      fecha.day == hoy.day) {
    return 'Hoy ${formatearHora(fecha)}';
  }
  if (fecha.year == ayer.year &&
      fecha.month == ayer.month &&
      fecha.day == ayer.day) {
    return 'Ayer ${formatearHora(fecha)}';
  }
  return '${formatearFechaCorta(fecha)} ${formatearHora(fecha)}';
}
