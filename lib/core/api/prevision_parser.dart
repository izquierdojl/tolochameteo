import '../models/prevision.dart';

double? _numero(Object? valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toDouble();
  final texto = valor.toString().trim().replaceAll(',', '.');
  if (texto.isEmpty) return null;
  return double.tryParse(texto);
}

int? _entero(Object? valor) {
  final numero = _numero(valor);
  return numero?.round();
}

DateTime? _fecha(Object? valor) {
  final texto = valor?.toString();
  if (texto == null || texto.isEmpty) return null;
  return DateTime.tryParse(texto);
}

List<dynamic> _lista(dynamic valor) {
  if (valor is List) return valor;
  return const [];
}

PrevisionMunicipio parsearDiariaJson(List<dynamic> datos) {
  if (datos.isEmpty) {
    throw const FormatException('AEMET no devolvió la previsión diaria');
  }
  final raiz = datos.first as Map<String, dynamic>;
  final prediccion = raiz['prediccion'] as Map<String, dynamic>? ?? const {};
  final dias = <DiaPrevision>[];

  for (final elemento in _lista(prediccion['dia'])) {
    final dia = elemento as Map<String, dynamic>;
    final fecha = _fecha(dia['fecha']);
    if (fecha == null) continue;

    final temperatura = dia['temperatura'] as Map<String, dynamic>? ?? const {};
    final sensacion = dia['sensTermica'] as Map<String, dynamic>? ?? const {};
    final humedad = dia['humedadRelativa'] as Map<String, dynamic>? ?? const {};

    dias.add(
      DiaPrevision(
        fecha: fecha,
        probPrecipitacion: _periodos(dia['probPrecipitacion']),
        cotaNieve: _periodos(dia['cotaNieveProv']),
        estadoCielo: _periodos(dia['estadoCielo']),
        viento: _vientos(dia['viento']),
        rachaMax: _periodos(dia['rachaMax']),
        temperaturasHora: _muestras(temperatura['dato']),
        sensacionesHora: _muestras(sensacion['dato']),
        tempMax: _numero(temperatura['maxima']),
        tempMin: _numero(temperatura['minima']),
        sensMax: _numero(sensacion['maxima']),
        sensMin: _numero(sensacion['minima']),
        humedadMax: _entero(humedad['maxima']),
        humedadMin: _entero(humedad['minima']),
        uvMax: _entero(dia['uvMax']),
      ),
    );
  }

  return PrevisionMunicipio(
    id: (raiz['id']?.toString() ?? '').padLeft(5, '0'),
    nombre: raiz['nombre']?.toString() ?? '',
    provincia: raiz['provincia']?.toString() ?? '',
    elaborado: _fecha(raiz['elaborado']),
    fuente: FuentePrevision.opendata,
    dias: dias,
  );
}

PrevisionMunicipio parsearHorariaJson(List<dynamic> datos) {
  if (datos.isEmpty) {
    throw const FormatException('AEMET no devolvió la previsión horaria');
  }
  final raiz = datos.first as Map<String, dynamic>;
  final prediccion = raiz['prediccion'] as Map<String, dynamic>? ?? const {};
  final horas = <String, HoraPrevision>{};

  for (final elemento in _lista(prediccion['dia'])) {
    final dia = elemento as Map<String, dynamic>;
    final fecha = _fecha(dia['fecha']);
    if (fecha == null) continue;

    final cielo = _mapaPeriodos(dia['estadoCielo']);
    final precipitacion = _mapaValores(dia['precipitacion']);
    final probPrecipitacion = _mapaValores(dia['probPrecipitacion']);
    final probTormenta = _mapaValores(dia['probTormenta']);
    final nieve = _mapaValores(dia['nieve']);
    final probNieve = _mapaValores(dia['probNieve']);
    final temperatura = _mapaValores(dia['temperatura']);
    final sensacion = _mapaValores(dia['sensTermica']);
    final humedad = _mapaValores(dia['humedadRelativa']);
    final viento = <String, _VientoJson>{};
    for (final item in _lista(dia['vientoAndRachaMax'])) {
      final mapa = item as Map<String, dynamic>;
      final periodo = mapa['periodo']?.toString();
      if (periodo == null) continue;
      final direccion = mapa['direccion'];
      final velocidad = mapa['velocidad'];
      if (direccion is List || velocidad is List) {
        viento[periodo] = _VientoJson(
          direccion: direccion is List && direccion.isNotEmpty
              ? direccion.first.toString()
              : '',
          velocidad: velocidad is List && velocidad.isNotEmpty
              ? _numero(velocidad.first)
              : null,
        );
      } else if (mapa['value'] != null) {
        viento[periodo] = _VientoJson(
          direccion: viento[periodo]?.direccion ?? '',
          velocidad: viento[periodo]?.velocidad,
          racha: _numero(mapa['value']),
        );
      }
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
      final codigo = cielo[clave]?.codigo ?? '';
      final descripcion = cielo[clave]?.descripcion ?? '';
      final valorViento = viento[clave];
      horas['${fechaHora.toIso8601String()}:$clave'] = HoraPrevision(
        fechaHora: fechaHora,
        codigoCielo: codigo,
        descripcionCielo: descripcion,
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
    id: (raiz['id']?.toString() ?? '').padLeft(5, '0'),
    nombre: raiz['nombre']?.toString() ?? '',
    provincia: raiz['provincia']?.toString() ?? '',
    elaborado: _fecha(raiz['elaborado']),
    fuente: FuentePrevision.opendata,
    horas: lista,
  );
}

class _Cielo {
  const _Cielo(this.codigo, this.descripcion);
  final String codigo;
  final String descripcion;
}

class _VientoJson {
  const _VientoJson({
    required this.direccion,
    required this.velocidad,
    this.racha,
  });
  final String direccion;
  final double? velocidad;
  final double? racha;
}

List<MuestraTemperatura> _muestras(dynamic valor) {
  final resultado = <MuestraTemperatura>[];
  for (final elemento in _lista(valor)) {
    final mapa = elemento as Map<String, dynamic>;
    final hora = int.tryParse(mapa['hora']?.toString() ?? '');
    final numero = _numero(mapa['value']);
    if (hora == null || numero == null) continue;
    resultado.add(MuestraTemperatura(hora: hora, valor: numero));
  }
  resultado.sort((a, b) => a.hora.compareTo(b.hora));
  return resultado;
}

List<PeriodoValor> _periodos(dynamic valor) {
  final resultado = <PeriodoValor>[];
  for (final elemento in _lista(valor)) {
    final mapa = elemento as Map<String, dynamic>;
    resultado.add(
      PeriodoValor(
        periodo: mapa['periodo']?.toString() ?? '',
        valor: _numero(mapa['value']),
        descripcion: mapa['descripcion']?.toString(),
      ),
    );
  }
  return resultado;
}

List<PeriodoViento> _vientos(dynamic valor) {
  final resultado = <PeriodoViento>[];
  for (final elemento in _lista(valor)) {
    final mapa = elemento as Map<String, dynamic>;
    final direccion = mapa['direccion'];
    final velocidad = mapa['velocidad'];
    resultado.add(
      PeriodoViento(
        periodo: mapa['periodo']?.toString() ?? '',
        direccion: direccion is List
            ? (direccion.isNotEmpty ? direccion.first.toString() : '')
            : (direccion?.toString() ?? ''),
        velocidad: velocidad is List
            ? (velocidad.isNotEmpty ? _numero(velocidad.first) : null)
            : _numero(velocidad),
      ),
    );
  }
  return resultado;
}

Map<String, _Cielo> _mapaPeriodos(dynamic valor) {
  final resultado = <String, _Cielo>{};
  for (final elemento in _lista(valor)) {
    final mapa = elemento as Map<String, dynamic>;
    final periodo = mapa['periodo']?.toString();
    if (periodo == null) continue;
    resultado[periodo] = _Cielo(
      mapa['value']?.toString() ?? '',
      mapa['descripcion']?.toString() ?? '',
    );
  }
  return resultado;
}

Map<String, double?> _mapaValores(dynamic valor) {
  final resultado = <String, double?>{};
  for (final elemento in _lista(valor)) {
    final mapa = elemento as Map<String, dynamic>;
    final periodo = mapa['periodo']?.toString();
    if (periodo == null) continue;
    resultado[periodo] = _numero(mapa['value']);
  }
  return resultado;
}

double? _valorBloque(Map<String, double?> valores, int hora) {
  if (valores.containsKey(hora.toString().padLeft(2, '0'))) {
    return valores[hora.toString().padLeft(2, '0')];
  }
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
