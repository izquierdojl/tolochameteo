import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/aviso.dart';
import '../../../core/models/preferencias_avisos.dart';
import 'configuracion_avisos_repositorio.dart';

class PreferenciasAvisosRepositorio {
  static const _claveActivas = 'avisos_notificaciones_activas';
  static const _claveNivel = 'avisos_nivel_minimo';
  static const _claveCercanos = 'avisos_notificar_cercanos';
  static const _claveSegundoPlano = 'avisos_segundo_plano';

  Future<PreferenciasAvisos> leer() async {
    final prefs = await SharedPreferences.getInstance();
    final radio = await ConfiguracionAvisosRepositorio().leerRadio();
    return PreferenciasAvisos(
      notificacionesActivas: prefs.getBool(_claveActivas) ?? false,
      nivelMinimo:
          NivelAviso.desdeTexto(prefs.getString(_claveNivel)) ??
          NivelAviso.amarillo,
      radioKm: radio,
      notificarCercanos: prefs.getBool(_claveCercanos) ?? false,
      segundoPlano: prefs.getBool(_claveSegundoPlano) ?? false,
    );
  }

  Future<void> guardar(PreferenciasAvisos preferencias) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveActivas, preferencias.notificacionesActivas);
    await prefs.setString(_claveNivel, preferencias.nivelMinimo.name);
    await prefs.setBool(_claveCercanos, preferencias.notificarCercanos);
    await prefs.setBool(_claveSegundoPlano, preferencias.segundoPlano);
    await ConfiguracionAvisosRepositorio().guardarRadio(preferencias.radioKm);
  }
}
