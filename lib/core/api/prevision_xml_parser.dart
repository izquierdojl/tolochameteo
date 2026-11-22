import 'package:xml/xml.dart';

import '../models/prevision.dart';

double? _numero(Object? valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toDouble();
  final texto = valor.toString().trim().replaceAll(',', '.');
  if (texto.isEmpty) return null;
  return double.tryParse(texto);
}

int? _entero(Object? valor) => _numero(valor)?.round();

String _texto(XmlElement elemento, String etiqueta) {
  final hijos = elemento.findElements(etiqueta);
  if (hijos.isEmpty) return '';
  return hijos.first.innerText.trim();
}

List<XmlElement> _hijos(XmlElement elemento, String etiqueta) =>
    elemento.findElements(etiqueta).toList();

XmlElement? _primero(XmlElement elemento, String etiqueta) {
  final hijos = _hijos(elemento, etiqueta);
  return hijos.isEmpty ? null : hijos.first;
}

PrevisionMunicipio parsearDiariaXml(XmlDocument documento) {
  final raiz = documento.rootElement;
  final dias = <DiaPrevision>[];

  for (final dia in _hijos(
    raiz,
    'prediccion',
  ).expand((prediccion) => _hijos(prediccion, 'dia'))) {
    final fecha = DateTime.tryParse(dia.getAttribute('fecha') ?? '');
    if (fecha == null) continue;

    final temperatura = _primero(dia, 'temperatura');
    final sensacion = _primero(dia, 'sens_termica');
    final humedad = _primero(dia, 'humedad_relativa');

    dias.add(
      DiaPrevision(
        fecha: fecha,
        probPrecipitacion: _periodosXml(dia, 'prob_precipitacion'),
        cotaNieve: _periodosXml(dia, 'cota_nieve_prov'),
        estadoCielo: _periodosXml(dia, 'estado_cielo', descripcion: true),
        viento: _vientosXml(dia),
        rachaMax: _periodosXml(dia, 'racha_max'),
        temperaturasHora: _muestrasXml(temperatura),
        sensacionesHora: _muestrasXml(sensacion),
        tempMax: _numero(
          temperatura == null ? null : _texto(temperatura, 'maxima'),
        ),
        tempMin: _numero(
          temperatura == null ? null : _texto(temperatura, 'minima'),
        ),
        sensMax: _numero(
          sensacion == null ? null : _texto(sensacion, 'maxima'),
        ),
        sensMin: _numero(
          sensacion == null ? null : _texto(sensacion, 'minima'),
        ),
        humedadMax: _entero(humedad == null ? null : _texto(humedad, 'maxima')),
        humedadMin: _entero(humedad == null ? null : _texto(humedad, 'minima')),
        uvMax: _entero(_texto(dia, 'uv_max')),
      ),
    );
  }

  return PrevisionMunicipio(
    id: raiz.getAttribute('id') ?? '',
    nombre: _texto(raiz, 'nombre'),
    provincia: _texto(raiz, 'provincia'),
    elaborado: DateTime.tryParse(_texto(raiz, 'elaborado')),
    fuente: FuentePrevision.xmlPublico,
    dias: dias,
  );
}

PrevisionMunicipio parsearHorariaXml(XmlDocument documento) {
  final raiz = documento.rootElement;
  final horas = <String, HoraPrevision>{};

  for (final dia in _hijos(
    raiz,
    'prediccion',
  ).expand((prediccion) => _hijos(prediccion, 'dia'))) {
    final fecha = DateTime.tryParse(dia.getAttribute('fecha') ?? '');
    if (fecha == null) continue;

    final cielo = <String, _CieloXml>{};
    for (final elemento in _hijos(dia, 'estado_cielo')) {
      final periodo = elemento.getAttribute('periodo');
      if (periodo == null) continue;
      cielo[periodo] = _CieloXml(
        elemento.innerText.trim(),
        elemento.getAttribute('descripcion') ?? '',
      );
    }

    final precipitacion = _mapaXml(dia, 'precipitacion');
    final probPrecipitacion = _mapaXml(dia, 'prob_precipitacion');
    final probTormenta = _mapaXml(dia, 'prob_tormenta');
    final nieve = _mapaXml(dia, 'nieve');
    final probNieve = _mapaXml(dia, 'prob_nieve');
    final temperatura = _mapaXml(dia, 'temperatura');
    final sensacion = _mapaXml(dia, 'sens_termica');
    final humedad = _mapaXml(dia, 'humedad_relativa');

    final viento = <String, _VientoXml>{};
    for (final elemento in _hijos(dia, 'viento')) {
      final periodo = elemento.getAttribute('periodo');
      if (periodo == null) continue;
      viento[periodo] = _VientoXml(
        direccion: _texto(elemento, 'direccion'),
        velocidad: _numero(_texto(elemento, 'velocidad')),
      );
    }
    for (final elemento in _hijos(dia, 'racha_max')) {
      final periodo = elemento.getAttribute('periodo');
      if (periodo == null) continue;
      final anterior = viento[periodo];
      viento[periodo] = _VientoXml(
        direccion: anterior?.direccion ?? '',
        velocidad: anterior?.velocidad,
        racha: _numero(elemento.innerText),
      );
    }

    final claves = <String>{
      ...cielo.keys,
      ...precipitacion.keys,
      ...temperatura.keys,
      ...sensacion.keys,
      ...humedad.keys,
      ...viento.keys,
    };

    for (final clave in claves) {
      final horaNumero = int.tryParse(clave);
      if (horaNumero == null || horaNumero < 0 || horaNumero > 23) continue;
      final fechaHora = DateTime(
        fecha.year,
        fecha.month,
        fecha.day,
        horaNumero,
      );
      final valorViento = viento[clave];
      horas['${fechaHora.toIso8601String()}:$clave'] = HoraPrevision(
        fechaHora: fechaHora,
        codigoCielo: cielo[clave]?.codigo ?? '',
        descripcionCielo: cielo[clave]?.descripcion ?? '',
        temperatura: temperatura[clave],
        sensacion: sensacion[clave],
        humedad: humedad[clave],
        precipitacion: precipitacion[clave],
        probPrecipitacion: _valorBloque(probPrecipitacion, horaNumero),
        probTormenta: _valorBloque(probTormenta, horaNumero),
        nieve: nieve[clave],
        probNieve: _valorBloque(probNieve, horaNumero),
        vientoDireccion: valorViento?.direccion ?? '',
        vientoVelocidad: valorViento?.velocidad,
        racha: valorViento?.racha,
      );
    }
  }

  final lista = horas.values.toList()
    ..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));

  return PrevisionMunicipio(
    id: raiz.getAttribute('id') ?? '',
    nombre: _texto(raiz, 'nombre'),
    provincia: _texto(raiz, 'provincia'),
    elaborado: DateTime.tryParse(_texto(raiz, 'elaborado')),
    fuente: FuentePrevision.xmlPublico,
    horas: lista,
  );
}

class _CieloXml {
  const _CieloXml(this.codigo, this.descripcion);
  final String codigo;
  final String descripcion;
}

class _VientoXml {
  const _VientoXml({
    required this.direccion,
    required this.velocidad,
    this.racha,
  });
  final String direccion;
  final double? velocidad;
  final double? racha;
}

List<PeriodoValor> _periodosXml(
  XmlElement dia,
  String etiqueta, {
  bool descripcion = false,
}) {
  final resultado = <PeriodoValor>[];
  for (final elemento in _hijos(dia, etiqueta)) {
    resultado.add(
      PeriodoValor(
        periodo: elemento.getAttribute('periodo') ?? '',
        valor: _numero(elemento.innerText),
        descripcion: descripcion
            ? (elemento.getAttribute('descripcion') ?? '')
            : null,
      ),
    );
  }
  return resultado;
}

List<MuestraTemperatura> _muestrasXml(XmlElement? elemento) {
  if (elemento == null) return const [];
  final resultado = <MuestraTemperatura>[];
  for (final dato in _hijos(elemento, 'dato')) {
    final hora = int.tryParse(dato.getAttribute('hora') ?? '');
    final valor = _numero(dato.innerText);
    if (hora == null || valor == null) continue;
    resultado.add(MuestraTemperatura(hora: hora, valor: valor));
  }
  resultado.sort((a, b) => a.hora.compareTo(b.hora));
  return resultado;
}

List<PeriodoViento> _vientosXml(XmlElement dia) {
  final resultado = <PeriodoViento>[];
  for (final elemento in _hijos(dia, 'viento')) {
    resultado.add(
      PeriodoViento(
        periodo: elemento.getAttribute('periodo') ?? '',
        direccion: _texto(elemento, 'direccion'),
        velocidad: _numero(_texto(elemento, 'velocidad')),
      ),
    );
  }
  return resultado;
}

Map<String, double?> _mapaXml(XmlElement dia, String etiqueta) {
  final resultado = <String, double?>{};
  for (final elemento in _hijos(dia, etiqueta)) {
    final periodo = elemento.getAttribute('periodo');
    if (periodo == null) continue;
    resultado[periodo] = _numero(elemento.innerText);
  }
  return resultado;
}

double? _valorBloque(Map<String, double?> valores, int hora) {
  final horaTexto = hora.toString().padLeft(2, '0');
  if (valores.containsKey(horaTexto)) return valores[horaTexto];
  for (final entrada in valores.entries) {
    final periodo = entrada.key;
    if (periodo.length != 4) continue;
    final inicio = int.tryParse(periodo.substring(0, 2));
    final fin = int.tryParse(periodo.substring(2, 4));
    if (inicio == null || fin == null) continue;
    final dentro = inicio < fin
        ? hora >= inicio && hora < fin
        : hora >= inicio || hora < fin;
    if (dentro) return entrada.value;
  }
  return null;
}
