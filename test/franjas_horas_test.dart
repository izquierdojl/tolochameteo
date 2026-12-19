import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/franjas_horas.dart';

HoraPrevision _hora(DateTime f, {double? t, double? p, double? r}) =>
    HoraPrevision(fechaHora: f, temperatura: t, precipitacion: p, racha: r);

void main() {
  test('agrupa en franjas de seis horas y cambia de día', () {
    final inicio = DateTime(2026, 11, 22, 4);
    final horas = [
      for (var i = 0; i < 24; i++) _hora(inicio.add(Duration(hours: i))),
    ];
    final franjas = agruparEnFranjas(horas);
    expect(franjas.map((f) => '${f.dia.day}-${f.inicio}'), [
      '22-0',
      '22-6',
      '22-12',
      '22-18',
      '23-0',
    ]);
    expect(franjas.first.horas.length, 2);
    expect(franjas.last.horas.length, 4);
    expect(franjas.first.etiqueta, '00–06 h');
    expect(franjas[3].etiqueta, '18–24 h');
  });

  test('resume temperatura, precipitación y racha con los datos presentes', () {
    final base = DateTime(2026, 11, 22, 6);
    final franja = agruparEnFranjas([
      _hora(base, t: 10, p: 0.5, r: 20),
      _hora(base.add(const Duration(hours: 1)), t: 14, p: 1),
      _hora(base.add(const Duration(hours: 2)), r: 35),
    ]).single;
    expect(franja.temperaturaMin, 10);
    expect(franja.temperaturaMax, 14);
    expect(franja.precipitacion, 1.5);
    expect(franja.rachaMaxima, 35);
  });

  test('sin valores el resumen es nulo', () {
    final franja = agruparEnFranjas([_hora(DateTime(2026, 11, 22, 12))]).single;
    expect(franja.temperaturaMin, isNull);
    expect(franja.precipitacion, isNull);
    expect(franja.rachaMaxima, isNull);
  });

  test('lista vacía no produce franjas', () {
    expect(agruparEnFranjas(const []), isEmpty);
  });
}
