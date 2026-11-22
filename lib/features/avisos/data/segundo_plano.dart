import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

abstract class ServicioSegundoPlano {
  bool get soportado;

  Future<void> activar();

  Future<void> desactivar();
}

class ServicioSegundoPlanoWorkmanager implements ServicioSegundoPlano {
  static const tarea = 'com.izquierdojl.tolochameteo.avisos';
  static const unica = 'avisos-aemet';

  @override
  bool get soportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> activar() async {
    if (!soportado) return;
    await Workmanager().registerPeriodicTask(
      unica,
      tarea,
      frequency: const Duration(minutes: 30),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  @override
  Future<void> desactivar() async {
    if (!soportado) return;
    await Workmanager().cancelByUniqueName(unica);
  }
}

class ServicioSegundoPlanoNulo implements ServicioSegundoPlano {
  @override
  bool get soportado => false;

  @override
  Future<void> activar() async {}

  @override
  Future<void> desactivar() async {}
}
