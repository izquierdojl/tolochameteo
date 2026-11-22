import 'package:material_ui/material_ui.dart';

import 'texto.dart';

enum SituacionCielo {
  despejado,
  pocoNuboso,
  nuboso,
  cubierto,
  lluvia,
  chubascos,
  nieve,
  tormenta,
  niebla,
}

bool esNoche(String codigo) => codigo.trim().toLowerCase().endsWith('n');

SituacionCielo situacionDesdeEstado(String codigo, String descripcion) {
  final texto = normalizarTexto('$codigo $descripcion');

  if (texto.contains('tormenta') || texto.contains('tronada')) {
    return SituacionCielo.tormenta;
  }
  if (texto.contains('nieve') ||
      texto.contains('aguanieve') ||
      texto.contains('ventisca')) {
    return SituacionCielo.nieve;
  }
  if (texto.contains('chubasco')) {
    return SituacionCielo.chubascos;
  }
  if (texto.contains('lluvia') ||
      texto.contains('llovizna') ||
      texto.contains('llorizna')) {
    return SituacionCielo.lluvia;
  }
  if (texto.contains('niebla') ||
      texto.contains('bruma') ||
      texto.contains('calima')) {
    return SituacionCielo.niebla;
  }
  if (texto.contains('cubierto')) {
    return SituacionCielo.cubierto;
  }
  if (texto.contains('poco nuboso') ||
      texto.contains('intervalos') ||
      texto.contains('nubes altas') ||
      texto.contains('nuboso escaso')) {
    return SituacionCielo.pocoNuboso;
  }
  if (texto.contains('muy nuboso') || texto.contains('nuboso')) {
    return SituacionCielo.nuboso;
  }
  if (texto.contains('despejado') || texto.contains('claro')) {
    return SituacionCielo.despejado;
  }

  return _situacionPorCodigo(codigo) ?? SituacionCielo.nuboso;
}

SituacionCielo? _situacionPorCodigo(String codigo) {
  final limpio = codigo.trim().toLowerCase().replaceAll('n', '');
  final numero = int.tryParse(limpio);
  if (numero == null) return null;

  if (numero == 11) return SituacionCielo.despejado;
  if (numero == 12 || numero == 13 || numero == 17) {
    return SituacionCielo.pocoNuboso;
  }
  if (numero == 14 || numero == 15) return SituacionCielo.nuboso;
  if (numero == 16) return SituacionCielo.cubierto;

  final decena = numero ~/ 10;
  return switch (decena) {
    2 || 4 => SituacionCielo.lluvia,
    3 || 7 => SituacionCielo.nieve,
    5 => SituacionCielo.chubascos,
    6 || 8 => SituacionCielo.tormenta,
    _ => SituacionCielo.nuboso,
  };
}

String nombreSituacion(SituacionCielo situacion) => switch (situacion) {
  SituacionCielo.despejado => 'Despejado',
  SituacionCielo.pocoNuboso => 'Poco nuboso',
  SituacionCielo.nuboso => 'Nuboso',
  SituacionCielo.cubierto => 'Cubierto',
  SituacionCielo.lluvia => 'Lluvia',
  SituacionCielo.chubascos => 'Chubascos',
  SituacionCielo.nieve => 'Nieve',
  SituacionCielo.tormenta => 'Tormenta',
  SituacionCielo.niebla => 'Niebla',
};

IconData iconoDesdeEstado(String codigo, String descripcion) {
  final noche = esNoche(codigo);
  return switch (situacionDesdeEstado(codigo, descripcion)) {
    SituacionCielo.despejado => noche ? Icons.nights_stay : Icons.wb_sunny,
    SituacionCielo.pocoNuboso => noche ? Icons.nights_stay : Icons.wb_cloudy,
    SituacionCielo.nuboso => Icons.cloud_queue,
    SituacionCielo.cubierto => Icons.cloud,
    SituacionCielo.lluvia => Icons.umbrella,
    SituacionCielo.chubascos => Icons.grain,
    SituacionCielo.nieve => Icons.ac_unit,
    SituacionCielo.tormenta => Icons.thunderstorm,
    SituacionCielo.niebla => Icons.foggy,
  };
}
