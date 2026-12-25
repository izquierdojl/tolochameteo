import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/version_release.dart';

class EstadoActualizaciones {
  const EstadoActualizaciones({
    this.automatica = true,
    this.ultimaConsulta,
    this.versionDescartada,
    this.release,
  });

  final bool automatica;
  final DateTime? ultimaConsulta;
  final String? versionDescartada;
  final VersionRelease? release;
}

class ActualizacionesRepositorio {
  static const _claveAutomatica = 'actualizaciones_automatica';
  static const _claveUltima = 'actualizaciones_ultima';
  static const _claveDescartada = 'actualizaciones_descartada';
  static const _claveRelease = 'actualizaciones_release';

  Future<EstadoActualizaciones> leer() async {
    final prefs = await SharedPreferences.getInstance();
    final automatica = prefs.get(_claveAutomatica);
    final ultima = prefs.get(_claveUltima);
    final descartada = prefs.get(_claveDescartada);
    return EstadoActualizaciones(
      automatica: automatica is bool ? automatica : true,
      ultimaConsulta: ultima is int ? _fecha(ultima) : null,
      versionDescartada: descartada is String ? descartada : null,
      release: _release(prefs.get(_claveRelease)),
    );
  }

  DateTime? _fecha(int milisegundos) {
    try {
      return DateTime.fromMillisecondsSinceEpoch(milisegundos);
    } on ArgumentError {
      return null;
    }
  }

  VersionRelease? _release(Object? texto) {
    if (texto is! String) return null;
    try {
      return VersionRelease.desdeJson(jsonDecode(texto));
    } on FormatException {
      return null;
    }
  }

  Future<void> guardarAutomatica(bool valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveAutomatica, valor);
  }

  Future<void> guardarConsulta(DateTime fecha, VersionRelease release) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveRelease, jsonEncode(release.aJson()));
    await prefs.setInt(_claveUltima, fecha.millisecondsSinceEpoch);
  }

  Future<void> descartar(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_claveDescartada, version);
  }
}
