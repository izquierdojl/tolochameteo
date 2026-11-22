import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../utilidades/iconos_meteo.dart';

class EscenaCielo extends StatelessWidget {
  const EscenaCielo({
    super.key,
    required this.codigo,
    required this.descripcion,
    this.tamano = 56,
  });

  final String codigo;
  final String descripcion;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = context.coloresMeteo;
    final situacion = situacionDesdeEstado(codigo, descripcion);
    final noche = esNoche(codigo);
    final nube = tema.colorScheme.onSurfaceVariant;

    Widget astro({double factor = 0.46}) => Icon(
      noche ? Icons.nightlight_round : Icons.wb_sunny,
      size: tamano * factor,
      color: noche ? colores.tempMin : colores.tempMax,
    );

    Widget nubePrincipal({double factor = 0.58, double opacidad = 0.9}) => Icon(
      Icons.cloud,
      size: tamano * factor,
      color: nube.withValues(alpha: opacidad),
    );

    Widget gotas() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tamano * 0.025),
            child: Icon(
              Icons.water_drop,
              size: tamano * 0.14,
              color: colores.precipitacion,
            ),
          ),
      ],
    );

    Widget copos() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 2; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tamano * 0.04),
            child: Icon(
              Icons.ac_unit,
              size: tamano * 0.16,
              color: colores.tempMin,
            ),
          ),
      ],
    );

    final hijos = <Widget>[];

    switch (situacion) {
      case SituacionCielo.despejado:
        hijos.add(Center(child: astro(factor: 0.56)));
      case SituacionCielo.pocoNuboso:
        hijos.add(
          Align(alignment: const Alignment(0.35, -0.45), child: astro()),
        );
        hijos.add(
          Align(
            alignment: const Alignment(-0.25, 0.3),
            child: nubePrincipal(factor: 0.5, opacidad: 0.85),
          ),
        );
      case SituacionCielo.nuboso:
        hijos.add(
          Align(alignment: const Alignment(-0.2, 0.28), child: nubePrincipal()),
        );
        hijos.add(
          Align(
            alignment: const Alignment(0.4, -0.35),
            child: nubePrincipal(factor: 0.38, opacidad: 0.55),
          ),
        );
      case SituacionCielo.cubierto:
        hijos.add(
          Align(
            alignment: const Alignment(-0.25, 0.2),
            child: nubePrincipal(factor: 0.62, opacidad: 0.95),
          ),
        );
        hijos.add(
          Align(
            alignment: const Alignment(0.35, -0.2),
            child: nubePrincipal(factor: 0.45, opacidad: 0.65),
          ),
        );
      case SituacionCielo.lluvia:
        if (noche) {
          hijos.add(
            Align(
              alignment: const Alignment(0.45, -0.45),
              child: astro(factor: 0.28),
            ),
          );
        }
        hijos.add(
          Align(
            alignment: const Alignment(0, -0.15),
            child: nubePrincipal(factor: 0.56),
          ),
        );
        hijos.add(
          Positioned(bottom: tamano * 0.02, left: 0, right: 0, child: gotas()),
        );
      case SituacionCielo.chubascos:
        hijos.add(
          Align(
            alignment: const Alignment(0.38, -0.42),
            child: astro(factor: 0.34),
          ),
        );
        hijos.add(
          Align(
            alignment: const Alignment(-0.15, -0.1),
            child: nubePrincipal(factor: 0.5),
          ),
        );
        hijos.add(
          Positioned(bottom: tamano * 0.02, left: 0, right: 0, child: gotas()),
        );
      case SituacionCielo.nieve:
        if (noche) {
          hijos.add(
            Align(
              alignment: const Alignment(0.45, -0.45),
              child: astro(factor: 0.28),
            ),
          );
        }
        hijos.add(
          Align(
            alignment: const Alignment(0, -0.15),
            child: nubePrincipal(factor: 0.56),
          ),
        );
        hijos.add(
          Positioned(bottom: tamano * 0.02, left: 0, right: 0, child: copos()),
        );
      case SituacionCielo.tormenta:
        hijos.add(
          Align(
            alignment: const Alignment(0, -0.2),
            child: nubePrincipal(factor: 0.58),
          ),
        );
        hijos.add(
          Positioned(
            bottom: tamano * 0.02,
            right: tamano * 0.3,
            child: Icon(
              Icons.bolt,
              size: tamano * 0.34,
              color: colores.tempMax,
            ),
          ),
        );
      case SituacionCielo.niebla:
        hijos.add(
          Center(
            child: Icon(
              Icons.foggy,
              size: tamano * 0.64,
              color: nube.withValues(alpha: 0.8),
            ),
          ),
        );
    }

    if (noche &&
        situacion != SituacionCielo.despejado &&
        situacion != SituacionCielo.lluvia &&
        situacion != SituacionCielo.nieve) {
      hijos.insert(
        0,
        Align(
          alignment: const Alignment(0.45, -0.5),
          child: astro(factor: 0.28),
        ),
      );
    }

    final nombre = nombreSituacion(situacion);
    final etiqueta = descripcion.isEmpty
        ? 'Cielo: $nombre${noche ? ' de noche' : ''}'
        : 'Cielo: $descripcion';

    return Semantics(
      label: etiqueta,
      excludeSemantics: true,
      child: Container(
        key: ValueKey('escena-${situacion.name}${noche ? '-noche' : ''}'),
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainerHigh,
          shape: BoxShape.circle,
          border: Border.all(
            color: tema.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Stack(alignment: Alignment.center, children: hijos),
      ),
    );
  }
}
