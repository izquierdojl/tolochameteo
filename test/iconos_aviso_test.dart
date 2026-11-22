import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/core/utilidades/iconos_aviso.dart';

void main() {
  test('asigna un icono a los fenómenos de AEMET', () {
    expect(iconoAviso('Costeros'), Icons.waves);
    expect(iconoAviso('Vientos'), Icons.air);
    expect(iconoAviso('Tormentas'), Icons.thunderstorm_outlined);
    expect(iconoAviso('Nevadas'), Icons.ac_unit);
    expect(iconoAviso('Lluvias'), Icons.water_drop_outlined);
    expect(iconoAviso('Nieblas'), Icons.visibility_off_outlined);
    expect(iconoAviso('Polvo en suspensión'), Icons.grain);
    expect(iconoAviso('Aludes'), Icons.landscape_outlined);
    expect(iconoAviso('Temperaturas máximas'), Icons.thermostat);
  });

  test('usa un icono genérico para un fenómeno desconocido', () {
    expect(iconoAviso('Fenómeno raro'), Icons.warning_amber_rounded);
    expect(iconoAviso(''), Icons.warning_amber_rounded);
  });
}
