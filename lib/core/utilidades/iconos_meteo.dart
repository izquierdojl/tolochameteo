import 'package:material_ui/material_ui.dart';

import 'texto.dart';

IconData iconoDesdeEstado(String codigo, String descripcion) {
  final texto = normalizarTexto('$codigo $descripcion');
  final noche = codigo.toLowerCase().endsWith('n');

  if (texto.contains('tormenta')) {
    return Icons.thunderstorm;
  }
  if (texto.contains('nieve') || texto.contains('aguanieve')) {
    return Icons.ac_unit;
  }
  if (texto.contains('lluvia') || texto.contains('chubasco')) {
    return Icons.umbrella;
  }
  if (texto.contains('niebla') || texto.contains('bruma')) {
    return Icons.foggy;
  }
  if (texto.contains('cubierto')) {
    return Icons.cloud;
  }
  if (texto.contains('muy nuboso') || texto.contains('nuboso')) {
    return Icons.cloud_queue;
  }
  if (texto.contains('intervalos') || texto.contains('nubes')) {
    return Icons.cloud_queue;
  }
  if (texto.contains('poco nuboso')) {
    return noche ? Icons.nights_stay : Icons.wb_cloudy;
  }
  if (texto.contains('despejado')) {
    return noche ? Icons.nights_stay : Icons.wb_sunny;
  }
  return noche ? Icons.nights_stay : Icons.wb_cloudy;
}
