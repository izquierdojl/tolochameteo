import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracionServidor {
  const ConfiguracionServidor({
    required this.activo,
    required this.url,
    required this.token,
  });

  final bool activo;
  final String url;
  final String token;
}

class ConfiguracionRepositorio {
  static const _claveApi = 'aemet_api_key';
  static const _claveTema = 'tema';
  static const _claveServidorActivo = 'servidor_activo';
  static const _claveServidorUrl = 'servidor_url';
  static const _claveServidorToken = 'servidor_token';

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

  Future<ConfiguracionServidor?> leerServidor() async {
    final prefs = await SharedPreferences.getInstance();
    final tieneActivo = prefs.containsKey(_claveServidorActivo);
    final tieneUrl = prefs.containsKey(_claveServidorUrl);
    final tieneToken = prefs.containsKey(_claveServidorToken);
    if (!tieneActivo && !tieneUrl && !tieneToken) return null;
    return ConfiguracionServidor(
      activo: prefs.getBool(_claveServidorActivo) ?? false,
      url: prefs.getString(_claveServidorUrl) ?? '',
      token: prefs.getString(_claveServidorToken) ?? '',
    );
  }

  Future<void> guardarServidor(ConfiguracionServidor configuracion) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveServidorActivo, configuracion.activo);
    await prefs.setString(_claveServidorUrl, configuracion.url.trim());
    await prefs.setString(_claveServidorToken, configuracion.token.trim());
  }
}
