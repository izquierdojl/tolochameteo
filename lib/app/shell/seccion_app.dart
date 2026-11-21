import 'package:material_ui/material_ui.dart';

enum SeccionApp { inicio, prevision, estaciones, mapas, explorar, ajustes }

extension SeccionAppUi on SeccionApp {
  String get titulo => switch (this) {
    SeccionApp.inicio => 'Inicio',
    SeccionApp.prevision => 'Previsión',
    SeccionApp.estaciones => 'Estaciones',
    SeccionApp.mapas => 'Mapas',
    SeccionApp.explorar => 'Explorar',
    SeccionApp.ajustes => 'Ajustes',
  };

  IconData get icono => switch (this) {
    SeccionApp.inicio => Icons.home_outlined,
    SeccionApp.prevision => Icons.calendar_month_outlined,
    SeccionApp.estaciones => Icons.sensors,
    SeccionApp.mapas => Icons.radar,
    SeccionApp.explorar => Icons.explore_outlined,
    SeccionApp.ajustes => Icons.settings_outlined,
  };

  IconData get iconoSeleccionado => switch (this) {
    SeccionApp.inicio => Icons.home,
    SeccionApp.prevision => Icons.calendar_month,
    SeccionApp.estaciones => Icons.sensors,
    SeccionApp.mapas => Icons.radar,
    SeccionApp.explorar => Icons.explore,
    SeccionApp.ajustes => Icons.settings,
  };
}
