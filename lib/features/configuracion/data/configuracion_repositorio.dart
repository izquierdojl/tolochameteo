import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracionRepositorio {
  static const _claveApi = 'aemet_api_key';
  static const _claveTema = 'tema';

  Future<String> leerApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_claveApi) ?? '';
  }

  Future<void> guardarApiKey(String valor) async {
    final prefs = await SharedPreferences.getInstance();
    if (valor.trim().isEmpty) {
      await prefs.remove(_claveApi);
    } else {
      await prefs.setString(_claveApi, valor.trim());
    }
  }

  Future<ThemeMode> leerTema() async {
    final prefs = await SharedPreferences.getInstance();
    return switch (prefs.getString(_claveTema)) {
      'claro' => ThemeMode.light,
      'oscuro' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> guardarTema(ThemeMode tema) async {
    final prefs = await SharedPreferences.getInstance();
    final valor = switch (tema) {
      ThemeMode.light => 'claro',
      ThemeMode.dark => 'oscuro',
      ThemeMode.system => 'sistema',
    };
    await prefs.setString(_claveTema, valor);
  }
}
