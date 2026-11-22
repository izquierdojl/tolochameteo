import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'seccion_app.dart';

class MenuLateral extends StatelessWidget {
  const MenuLateral({
    super.key,
    required this.seccion,
    required this.onSeleccionar,
    this.avisosCount = 0,
  });

  final SeccionApp seccion;
  final ValueChanged<SeccionApp> onSeleccionar;
  final int avisosCount;

  Widget _icono(SeccionApp seccion, {required bool seleccionado}) {
    final icono = Icon(
      seleccionado ? seccion.iconoSeleccionado : seccion.icono,
    );
    if (seccion != SeccionApp.avisos || avisosCount <= 0) return icono;
    return Badge.count(count: avisosCount, child: icono);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return NavigationDrawer(
      selectedIndex: SeccionApp.values.indexOf(seccion),
      onDestinationSelected: (indice) =>
          onSeleccionar(SeccionApp.values[indice]),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/tolochameteo.svg',
                width: 44,
                height: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TolochaMeteo',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Meteorología clara',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(indent: 20, endIndent: 20),
        for (final elemento in SeccionApp.values)
          NavigationDrawerDestination(
            icon: _icono(elemento, seleccionado: false),
            selectedIcon: _icono(elemento, seleccionado: true),
            label: Text(elemento.titulo),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Text(
            'Datos de AEMET · Radar RainViewer · Mapas OpenStreetMap',
            style: TextStyle(fontSize: 10),
          ),
        ),
      ],
    );
  }
}
