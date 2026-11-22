import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/utilidades/contenido_notificacion.dart';

import 'avisos_test_helpers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  test('construye título, cuerpo y clave', () {
    final aviso = avisoAfectadoDemo(nivel: NivelAviso.naranja);
    final contenido = construirContenidoNotificacion(aviso);

    expect(contenido.titulo, 'Aviso naranja por costeros');
    expect(contenido.cuerpo, contains('Litoral cántabro'));
    expect(contenido.cuerpo, contains('Santander'));
    expect(contenido.cuerpo, contains('hasta'));
    expect(contenido.clave, aviso.aviso.clave);
  });

  test('resume varios favoritos y usa solo los cercanos si no hay dentro', () {
    final aviso = AvisoAfectado(
      aviso: avisoDemo(),
      favoritos: const [
        FavoritoAfectado(favorito: favoritoDemo, dentro: false, distanciaKm: 6),
        FavoritoAfectado(favorito: estacionDemo, dentro: false, distanciaKm: 8),
      ],
    );

    final contenido = construirContenidoNotificacion(aviso);

    expect(contenido.cuerpo, contains('Santander'));
    expect(contenido.cuerpo, contains('Santander aeropuerto'));
  });
}
