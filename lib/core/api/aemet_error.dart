enum TipoErrorAemet {
  sinClave,
  claveInvalida,
  rechazo,
  tokenServidor,
  noAutorizado,
  noEncontrado,
  limite,
  red,
  formato,
  desconocido,
}

class AemetError implements Exception {
  const AemetError(this.tipo, [this.detalle]);

  final TipoErrorAemet tipo;
  final String? detalle;

  String get mensaje => switch (tipo) {
    TipoErrorAemet.sinClave => 'Falta la clave de AEMET. Añádela en Ajustes para consultar estaciones y datos de observación.',
    TipoErrorAemet.claveInvalida => 'La clave no tiene el formato de AEMET. Debe ser el token que empieza por «eyJ», con dos puntos y sin espacios ni texto adicional.',
    TipoErrorAemet.rechazo => 'AEMET ha rechazado la petición. Comprueba que en el campo de la clave solo está el token JWT, sin texto de correos ni espacios.',
    TipoErrorAemet.tokenServidor => 'El token del servidor central no es válido. Revísalo en Ajustes o pide uno nuevo.',
    TipoErrorAemet.noAutorizado =>
      'AEMET ha rechazado la clave. Revísala en Ajustes.',
    TipoErrorAemet.noEncontrado => 'AEMET no tiene datos para esta consulta. Prueba con otra estación o más tarde.',
    TipoErrorAemet.limite => 'AEMET ha recibido demasiadas peticiones. Espera un momento y vuelve a intentarlo.',
    TipoErrorAemet.red =>
      'No hay conexión o AEMET no responde. Comprueba la red y reintenta.',
    TipoErrorAemet.formato => 'La respuesta de AEMET no tiene el formato esperado. Inténtalo de nuevo más tarde.',
    TipoErrorAemet.desconocido =>
      detalle ?? 'No se ha podido completar la consulta a AEMET.',
  };

  @override
  String toString() => 'AemetError($tipo, $detalle)';
}
