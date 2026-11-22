import 'package:material_ui/material_ui.dart';

import 'texto.dart';

IconData iconoAviso(String fenomeno) {
  final texto = normalizarTexto(fenomeno);
  if (texto.contains('costa') ||
      texto.contains('coster') ||
      texto.contains('mar')) {
    return Icons.waves;
  }
  if (texto.contains('viento') || texto.contains('racha')) return Icons.air;
  if (texto.contains('tormenta') || texto.contains('tronada')) {
    return Icons.thunderstorm_outlined;
  }
  if (texto.contains('nieve') || texto.contains('nevada')) {
    return Icons.ac_unit;
  }
  if (texto.contains('lluvia') || texto.contains('precipit')) {
    return Icons.water_drop_outlined;
  }
  if (texto.contains('niebla') || texto.contains('bruma')) {
    return Icons.visibility_off_outlined;
  }
  if (texto.contains('polvo') || texto.contains('calima')) return Icons.grain;
  if (texto.contains('alud')) return Icons.landscape_outlined;
  if (texto.contains('deshielo')) return Icons.water;
  if (texto.contains('galerna')) return Icons.storm;
  if (texto.contains('temperatura')) return Icons.thermostat;
  if (texto.contains('granizo')) return Icons.grain;
  return Icons.warning_amber_rounded;
}
