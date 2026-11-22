import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracionAvisosRepositorio {
  static const _claveRadio = 'avisos_radio_km';
  static const radioPorDefecto = 15.0;
  static const radioMinimo = 0.0;
  static const radioMaximo = 50.0;

  Future<double> leerRadio() async {
    final prefs = await SharedPreferences.getInstance();
    final valor = prefs.getDouble(_claveRadio);
    if (valor == null) return radioPorDefecto;
    return valor.clamp(radioMinimo, radioMaximo);
  }

  Future<void> guardarRadio(double valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_claveRadio, valor.clamp(radioMinimo, radioMaximo));
  }
}
