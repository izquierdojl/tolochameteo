import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tolochameteo/core/utilidades/formato.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  test('esMismoDia compara el día local e ignora la hora', () {
    expect(
      esMismoDia(DateTime(2026, 11, 22, 0, 5), DateTime(2026, 11, 22, 23, 55)),
      isTrue,
    );
    expect(
      esMismoDia(DateTime(2026, 11, 22, 23, 55), DateTime(2026, 11, 23, 0, 5)),
      isFalse,
    );
  });

  test('formatearDiaRelativo distingue hoy, mañana, ayer y otro día', () {
    final referencia = DateTime(2026, 11, 22, 12);

    expect(
      formatearDiaRelativo(DateTime(2026, 11, 22, 8), referencia: referencia),
      'Hoy, domingo 22 de noviembre',
    );
    expect(
      formatearDiaRelativo(DateTime(2026, 11, 23, 8), referencia: referencia),
      'Mañana, lunes 23 de noviembre',
    );
    expect(
      formatearDiaRelativo(DateTime(2026, 11, 21, 8), referencia: referencia),
      'Ayer, sábado 21 de noviembre',
    );
    expect(
      formatearDiaRelativo(DateTime(2026, 11, 24, 8), referencia: referencia),
      'Martes 24 de noviembre',
    );
    expect(
      formatearDiaRelativo(DateTime(2027, 1, 5, 8), referencia: referencia),
      'Martes 5 de enero de 2027',
    );
  });

  test('formatearHoraConDia añade el contexto del día a la hora', () {
    final referencia = DateTime(2026, 11, 22, 12);

    expect(formatearDiaCorto(DateTime(2026, 11, 24)), 'Mar 24');
    expect(
      formatearHoraConDia(
        DateTime(2026, 11, 22, 14, 5),
        referencia: referencia,
      ),
      'Hoy 14:05',
    );
    expect(
      formatearHoraConDia(DateTime(2026, 11, 23, 2), referencia: referencia),
      'Mañana 02:00',
    );
    expect(
      formatearHoraConDia(DateTime(2026, 11, 21, 23), referencia: referencia),
      'Ayer 23:00',
    );
    expect(
      formatearHoraConDia(DateTime(2026, 11, 24, 8), referencia: referencia),
      'Mar 24, 08:00',
    );
  });

  test('formatearHoraDato mantiene Hoy, Ayer y la fecha corta', () {
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day, 10, 15);
    final ayer = DateTime(ahora.year, ahora.month, ahora.day - 1, 23);
    final anterior = DateTime(ahora.year, ahora.month, ahora.day - 3, 8);

    expect(formatearHoraDato(hoy), 'Hoy 10:15');
    expect(formatearHoraDato(ayer), 'Ayer 23:00');
    expect(
      formatearHoraDato(anterior),
      '${formatearFechaCorta(anterior)} 08:00',
    );
  });

  test('formatearVelocidadMs usa m/s y deja guion si falta', () {
    expect(formatearVelocidadMs(11.6666), '11,7 m/s');
    expect(formatearVelocidadMs(null), '—');
  });
}
