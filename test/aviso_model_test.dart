import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/models/favorito.dart';

void main() {
  Aviso aviso({
    NivelAviso nivel = NivelAviso.amarillo,
    DateTime? inicio,
    DateTime? fin,
  }) => Aviso(
    id: 'aviso-1',
    zonaId: '663901',
    zonaNombre: 'Litoral cántabro',
    fenomeno: 'Costeros',
    nivel: nivel,
    inicio: inicio ?? DateTime.utc(2026, 11, 22, 7),
    fin: fin ?? DateTime.utc(2026, 11, 22, 11),
    poligonos: const [
      [
        LatLng(43.4, -4.1),
        LatLng(43.5, -4.1),
        LatLng(43.5, -3.9),
        LatLng(43.4, -3.9),
      ],
    ],
  );

  const favorito = Favorito(
    tipo: TipoFavorito.municipio,
    id: '39075',
    nombre: 'Santander',
    provincia: 'Cantabria',
    comunidad: 'Cantabria',
    latitud: 43.46,
    longitud: -3.81,
  );

  test('interpreta los niveles de AEMET y su severidad', () {
    expect(NivelAviso.desdeTexto('amarillo'), NivelAviso.amarillo);
    expect(NivelAviso.desdeTexto('NARANJA'), NivelAviso.naranja);
    expect(NivelAviso.desdeTexto('rojo'), NivelAviso.rojo);
    expect(NivelAviso.desdeTexto('verde'), isNull);
    expect(NivelAviso.desdeTexto(null), isNull);

    expect(NivelAviso.desdeSeveridad('Moderate'), NivelAviso.amarillo);
    expect(NivelAviso.desdeSeveridad('Severe'), NivelAviso.naranja);
    expect(NivelAviso.desdeSeveridad('Extreme'), NivelAviso.rojo);
    expect(NivelAviso.desdeSeveridad('Unknown'), isNull);
  });

  test('ordena los niveles de menor a mayor prioridad', () {
    expect(
      NivelAviso.amarillo.prioridad,
      lessThan(NivelAviso.naranja.prioridad),
    );
    expect(NivelAviso.naranja.prioridad, lessThan(NivelAviso.rojo.prioridad));
    expect(NivelAviso.rojo.etiqueta, 'Rojo');
  });

  test('distingue activo, próximo y caducado', () {
    final ahora = DateTime.utc(2026, 11, 22, 9);
    final activo = aviso();
    expect(activo.activoEn(ahora), isTrue);
    expect(activo.proximoEn(ahora), isFalse);

    final proximo = aviso(
      inicio: DateTime.utc(2026, 11, 22, 12),
      fin: DateTime.utc(2026, 11, 22, 15),
    );
    expect(proximo.activoEn(ahora), isFalse);
    expect(proximo.proximoEn(ahora), isTrue);

    final caducado = aviso(
      inicio: DateTime.utc(2026, 11, 21, 7),
      fin: DateTime.utc(2026, 11, 21, 11),
    );
    expect(caducado.activoEn(ahora), isFalse);
    expect(caducado.proximoEn(ahora), isFalse);
  });

  test('la clave no depende del nivel ni de la descripción', () {
    final a = aviso(nivel: NivelAviso.amarillo);
    final b = aviso(nivel: NivelAviso.rojo);
    expect(a.clave, b.clave);
    expect(a.clave, '663901|COSTEROS|2026-11-22T07:00:00.000Z');
  });

  test('un aviso afectado resume favoritos dentro y cerca', () {
    final afectado = AvisoAfectado(
      aviso: aviso(),
      favoritos: const [
        FavoritoAfectado(favorito: favorito, dentro: true, distanciaKm: 0),
        FavoritoAfectado(
          favorito: Favorito(
            tipo: TipoFavorito.estacion,
            id: '1101',
            nombre: 'Santander aeropuerto',
            provincia: 'Cantabria',
            comunidad: 'Cantabria',
            latitud: 43.43,
            longitud: -3.82,
          ),
          dentro: false,
          distanciaKm: 6.4,
        ),
      ],
    );

    expect(afectado.afecta, isTrue);
    expect(afectado.dentro, hasLength(1));
    expect(afectado.cerca, hasLength(1));
    expect(afectado.distanciaMinima, 0);
  });

  test('sin favoritos dentro no se considera afectado', () {
    final afectado = AvisoAfectado(
      aviso: aviso(),
      favoritos: const [
        FavoritoAfectado(favorito: favorito, dentro: false, distanciaKm: 8.2),
      ],
    );

    expect(afectado.afecta, isFalse);
    expect(afectado.dentro, isEmpty);
    expect(afectado.cerca, hasLength(1));
    expect(afectado.distanciaMinima, 8.2);
  });
}
