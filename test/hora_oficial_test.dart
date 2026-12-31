import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/utilidades/hora_oficial.dart';

void main() {
  group('hora oficial', () {
    test('península e invierno usan UTC+1', () {
      expect(
        horaOficial(DateTime.utc(2026, 1, 15, 10, 20), '28079'),
        DateTime(2026, 1, 15, 11, 20),
      );
    });

    test('Canarias e invierno usan UTC+0', () {
      expect(
        horaOficial(DateTime.utc(2026, 1, 15, 10, 20), '35016'),
        DateTime(2026, 1, 15, 10, 20),
      );
      expect(
        horaOficial(DateTime.utc(2026, 1, 15, 10, 20), '38038'),
        DateTime(2026, 1, 15, 10, 20),
      );
    });

    test('península y verano usan UTC+2', () {
      expect(
        horaOficial(DateTime.utc(2026, 7, 15, 10, 20), '28079'),
        DateTime(2026, 7, 15, 12, 20),
      );
    });

    test('Canarias y verano usan UTC+1', () {
      expect(
        horaOficial(DateTime.utc(2026, 7, 15, 10, 20), '38038'),
        DateTime(2026, 7, 15, 11, 20),
      );
    });

    test('cambia al horario de verano el último domingo de marzo', () {
      expect(
        horaOficial(DateTime.utc(2026, 3, 29, 0, 59, 59), '28079'),
        DateTime(2026, 3, 29, 1, 59, 59),
      );
      expect(
        horaOficial(DateTime.utc(2026, 3, 29, 1), '28079'),
        DateTime(2026, 3, 29, 3),
      );
      expect(
        horaOficial(DateTime.utc(2026, 3, 29, 1), '35016'),
        DateTime(2026, 3, 29, 2),
      );
    });

    test('vuelve al horario de invierno el último domingo de octubre', () {
      expect(
        horaOficial(DateTime.utc(2026, 10, 25, 0, 59, 59), '28079'),
        DateTime(2026, 10, 25, 2, 59, 59),
      );
      expect(
        horaOficial(DateTime.utc(2026, 10, 25, 1), '28079'),
        DateTime(2026, 10, 25, 2),
      );
      expect(
        horaOficial(DateTime.utc(2026, 10, 25, 1), '38038'),
        DateTime(2026, 10, 25, 1),
      );
    });

    test('cambia de día al sumar el desplazamiento', () {
      expect(
        horaOficial(DateTime.utc(2026, 7, 15, 23, 30), '28079'),
        DateTime(2026, 7, 16, 1, 30),
      );
      expect(
        horaOficial(DateTime.utc(2026, 7, 15, 23, 30), '35016'),
        DateTime(2026, 7, 16, 0, 30),
      );
    });
  });

  group('selección de la hora actual', () {
    final ahora = DateTime.utc(2026, 12, 30, 13, 20);
    final hoy = HoraPrevision(
      fechaHora: DateTime(2026, 12, 30, 14),
      temperatura: 18,
    );
    final otroDia = HoraPrevision(
      fechaHora: DateTime(2026, 12, 31, 14),
      temperatura: 20,
    );

    test('encuentra la entrada con el mismo día y hora', () {
      final seleccion = seleccionarHoraActual(
        [HoraPrevision(fechaHora: DateTime(2026, 12, 30, 13)), hoy, otroDia],
        ahora,
        '28079',
      );
      expect(seleccion, same(hoy));
    });

    test('Canarias usa su hora local', () {
      final trece = HoraPrevision(
        fechaHora: DateTime(2026, 12, 30, 13),
        temperatura: 22,
      );
      final seleccion = seleccionarHoraActual([hoy, trece], ahora, '38038');
      expect(seleccion, same(trece));
    });

    test('lista vacía devuelve null', () {
      expect(seleccionarHoraActual(const [], ahora, '28079'), isNull);
    });

    test('hora ausente devuelve null', () {
      final seleccion = seleccionarHoraActual(
        [
          HoraPrevision(fechaHora: DateTime(2026, 12, 30, 12)),
          HoraPrevision(fechaHora: DateTime(2026, 12, 30, 15)),
        ],
        ahora,
        '28079',
      );
      expect(seleccion, isNull);
    });

    test('no confunde la misma hora de otro día', () {
      expect(seleccionarHoraActual([otroDia], ahora, '28079'), isNull);
    });
  });
}
