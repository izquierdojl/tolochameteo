import 'package:flutter/services.dart';

abstract interface class ServicioInstalador {
  Future<bool> puedeInstalar();

  Future<bool> pedirPermiso();

  Future<bool> abrirInstalador(String ruta);
}

class ServicioInstaladorAndroid implements ServicioInstalador {
  const ServicioInstaladorAndroid();

  static const _canal = MethodChannel(
    'com.izquierdojl.tolochameteo/actualizacion',
  );

  Future<bool> _llamar(String metodo, [Object? argumentos]) async {
    try {
      return await _canal.invokeMethod<bool>(metodo, argumentos) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> puedeInstalar() => _llamar('puedeInstalar');

  @override
  Future<bool> pedirPermiso() => _llamar('pedirPermiso');

  @override
  Future<bool> abrirInstalador(String ruta) =>
      _llamar('abrirInstalador', {'ruta': ruta});
}
