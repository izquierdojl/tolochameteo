import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/aviso.dart';

class EstadoNotificaciones {
  const EstadoNotificaciones({
    required this.baselineHecho,
    required this.niveles,
  });

  final bool baselineHecho;
  final Map<String, NivelAviso> niveles;

  factory EstadoNotificaciones.vacio() =>
      const EstadoNotificaciones(baselineHecho: false, niveles: {});

  EstadoNotificaciones copyWith({
    bool? baselineHecho,
    Map<String, NivelAviso>? niveles,
  }) => EstadoNotificaciones(
    baselineHecho: baselineHecho ?? this.baselineHecho,
    niveles: niveles ?? this.niveles,
  );
}

class EstadoNotificacionesRepositorio {
  static const _clave = 'avisos_notificados_v1';

  Future<EstadoNotificaciones> leer() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_clave);
    if (texto == null || texto.isEmpty) return EstadoNotificaciones.vacio();
    try {
      final datos = jsonDecode(texto);
      if (datos is! Map<String, dynamic>) return EstadoNotificaciones.vacio();
      final baseline = datos['baseline'] == true;
      final niveles = <String, NivelAviso>{};
      final guardados = datos['avisos'];
      if (guardados is Map<String, dynamic>) {
        for (final entrada in guardados.entries) {
          final nivel = NivelAviso.desdeTexto(entrada.value?.toString());
          if (nivel != null) niveles[entrada.key] = nivel;
        }
      }
      return EstadoNotificaciones(baselineHecho: baseline, niveles: niveles);
    } on FormatException {
      return EstadoNotificaciones.vacio();
    }
  }

  Future<void> guardar(EstadoNotificaciones estado) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _clave,
      jsonEncode({
        'baseline': estado.baselineHecho,
        'avisos': {
          for (final entrada in estado.niveles.entries)
            entrada.key: entrada.value.name,
        },
      }),
    );
  }
}
