import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/periodos_dia.dart';

void main() {
  test('prefiere los periodos 00-12 y 12-24 y combina sus datos', () {
    final dia = DiaPrevision(
      fecha: DateTime(2026, 11, 22),
      estadoCielo: const [
        PeriodoValor(periodo: '12-24', valor: 24, descripcion: 'Lluvia'),
        PeriodoValor(periodo: '00-12', valor: 14, descripcion: 'Nuboso'),
        PeriodoValor(periodo: '00-06', valor: 14, descripcion: 'Nuboso'),
      ],
      probPrecipitacion: const [
        PeriodoValor(periodo: '00-12', valor: 40),
        PeriodoValor(periodo: '12-24', valor: 80),
      ],
      viento: const [
        PeriodoViento(periodo: '00-12', direccion: 'NE', velocidad: 10),
        PeriodoViento(periodo: '12-24', direccion: 'E', velocidad: 20),
      ],
      rachaMax: const [
        PeriodoValor(periodo: '00-12', valor: 30),
        PeriodoValor(periodo: '12-24', valor: 45),
      ],
      cotaNieve: const [
        PeriodoValor(periodo: '00-12', valor: 1500),
        PeriodoValor(periodo: '12-24', valor: 1300),
      ],
    );

    final periodos = periodosVisibles(dia);

    expect(periodos, hasLength(2));
    expect(periodos[0].periodo, '00-12');
    expect(periodos[0].descripcionCielo, 'Nuboso');
    expect(periodos[0].probabilidadPrecipitacion, 40);
    expect(periodos[0].vientoDireccion, 'NE');
    expect(periodos[0].vientoVelocidad, 10);
    expect(periodos[0].racha, 30);
    expect(periodos[0].cotaNieve, 1500);
    expect(periodos[1].periodo, '12-24');
    expect(periodos[1].descripcionCielo, 'Lluvia');
    expect(periodos[1].tieneViento, isTrue);
  });

  test('cae a 00-24 cuando no hay periodos partidos', () {
    final dia = DiaPrevision(
      fecha: DateTime(2026, 11, 22),
      estadoCielo: const [
        PeriodoValor(periodo: '00-24', valor: 14, descripcion: 'Nuboso'),
      ],
    );

    final periodos = periodosVisibles(dia);

    expect(periodos, hasLength(1));
    expect(periodos.first.periodo, '00-24');
    expect(periodos.first.etiqueta, 'Todo el día');
  });

  test('omite periodos sin datos y devuelve una lista vacía', () {
    final dia = DiaPrevision(fecha: DateTime(2026, 11, 22));

    expect(periodosVisibles(dia), isEmpty);
  });

  test('mantiene los datos incompletos sin inventar valores', () {
    final dia = DiaPrevision(
      fecha: DateTime(2026, 11, 22),
      estadoCielo: const [
        PeriodoValor(periodo: '00-12', valor: 14, descripcion: 'Nuboso'),
      ],
    );

    final periodo = periodosVisibles(dia).single;

    expect(periodo.probabilidadPrecipitacion, isNull);
    expect(periodo.vientoVelocidad, isNull);
    expect(periodo.tieneViento, isFalse);
    expect(periodo.racha, isNull);
    expect(periodo.cotaNieve, isNull);
  });
}
