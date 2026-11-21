import 'package:xml/xml.dart';

import '../models/resumen_diario.dart';
import 'aemet_error.dart';

ResumenDiarioEstacion parseResumenDiario(String xml) {
  final XmlDocument documento;
  try {
    documento = XmlDocument.parse(xml);
  } on XmlException {
    throw const AemetError(TipoErrorAemet.formato);
  } on FormatException {
    throw const AemetError(TipoErrorAemet.formato);
  }

  final estaciones = documento.findAllElements('estacion');
  if (estaciones.isEmpty) {
    throw const AemetError(TipoErrorAemet.formato);
  }

  final elaboradoElemento = documento.findAllElements('elaborado');
  final elaborado = elaboradoElemento.isEmpty
      ? null
      : DateTime.tryParse(elaboradoElemento.first.getAttribute('local') ?? '');

  final dias = <ResumenDiarioDia>[];
  for (final periodo in estaciones.first.findElements('periodo')) {
    final fecha = DateTime.tryParse(periodo.getAttribute('local') ?? '');
    if (fecha == null) continue;
    final viento = _numero(periodo, 'vmax');
    final racha = _numero(periodo, 'racha');
    dias.add(
      ResumenDiarioDia(
        fecha: fecha,
        temperaturaMedia: _numero(periodo, 'tmed'),
        temperaturaMin: _numero(periodo, 'tmin'),
        temperaturaMax: _numero(periodo, 'tmax'),
        precipitacion: _precipitacion(periodo),
        vientoMaximo: viento == null ? null : viento / 3.6,
        rachaMax: racha == null ? null : racha / 3.6,
        horaTemperaturaMin: _hora(periodo, 'tmin'),
        horaTemperaturaMax: _hora(periodo, 'tmax'),
        horaRachaMax: _hora(periodo, 'racha'),
      ),
    );
  }

  if (dias.isEmpty) {
    throw const AemetError(TipoErrorAemet.formato);
  }
  dias.sort((a, b) => a.fecha.compareTo(b.fecha));
  return ResumenDiarioEstacion(elaborado: elaborado, dias: dias);
}

String? _texto(XmlElement periodo, String nombre) {
  final elementos = periodo.findElements(nombre);
  if (elementos.isEmpty) return null;
  final texto = elementos.first.innerText.trim();
  return texto.isEmpty ? null : texto;
}

double? _numero(XmlElement periodo, String nombre) {
  final texto = _texto(periodo, nombre);
  if (texto == null) return null;
  return double.tryParse(texto.replaceAll(',', '.'));
}

String? _hora(XmlElement periodo, String nombre) {
  final elementos = periodo.findElements(nombre);
  if (elementos.isEmpty) return null;
  final hora = elementos.first.getAttribute('hora_local');
  return hora == null || hora.isEmpty ? null : hora;
}

double? _precipitacion(XmlElement periodo) {
  final diaria = _numero(periodo, 'pre_0024');
  if (diaria != null) return diaria;
  final tramos = [
    'pre_0006',
    'pre_0612',
    'pre_1218',
    'pre_1824',
  ].map((nombre) => _numero(periodo, nombre)).toList();
  if (tramos.any((valor) => valor == null)) return null;
  return tramos.fold<double>(0, (total, valor) => total + valor!);
}
