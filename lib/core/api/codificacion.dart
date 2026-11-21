import 'dart:convert';

/// AEMET mezcla UTF-8 y ISO-8859-1/15 según el recurso y el nodo CDN.
/// Se prueba UTF-8 estricto y, si falla, se cae a latin1.
String decodificarBytes(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

String limpiarBom(String texto) {
  if (texto.startsWith('\uFEFF')) return texto.substring(1);
  return texto;
}
