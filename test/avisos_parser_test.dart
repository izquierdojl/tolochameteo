import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/api/avisos_parser.dart';
import 'package:tolochameteo/core/models/aviso.dart';

String fixture(String nombre) =>
    File('test/fixtures/$nombre').readAsStringSync();

void main() {
  test('parsea el feed de España y separa el estado completo', () {
    final feed = parsearFeedAvisos(fixture('avisos_feed.xml'));

    expect(feed.avisos, isNotEmpty);
    expect(feed.avisos.length, 41);
    expect(feed.estadoCompletoUrl, endsWith('.tar.gz'));
    expect(feed.actualizado, isNotNull);
    expect(
      feed.avisos.map((aviso) => aviso.nivel),
      contains(NivelAviso.naranja),
    );
    expect(
      feed.avisos.map((aviso) => aviso.nivel),
      isNot(contains(NivelAviso.rojo)),
    );
  });

  test('parsea un CAP naranja con polígono, probabilidad e instrucción', () {
    final avisos = parsearCapAvisos(
      fixture('aviso_cap_naranja.xml'),
      enlace: 'https://www.aemet.es/aviso',
    );

    expect(avisos, hasLength(1));
    final aviso = avisos.single;
    expect(aviso.nivel, NivelAviso.naranja);
    expect(aviso.fenomeno, 'Costeros');
    expect(aviso.zonaId, '663901C');
    expect(aviso.zonaNombre, contains('Litoral cántabro'));
    expect(aviso.probabilidad, '40%-70%');
    expect(aviso.descripcion, contains('Viento del Oeste'));
    expect(aviso.instruccion, contains('Esté preparado'));
    expect(aviso.poligonos, hasLength(1));
    expect(aviso.poligonos.single.length, greaterThan(3));
    expect(aviso.inicio.isUtc, isTrue);
    expect(aviso.fin.isAfter(aviso.inicio), isTrue);
    expect(aviso.enlace, 'https://www.aemet.es/aviso');
  });

  test('parsea un CAP amarillo y su ventana horaria', () {
    final avisos = parsearCapAvisos(fixture('aviso_cap_amarillo.xml'));

    expect(avisos, hasLength(1));
    final aviso = avisos.single;
    expect(aviso.nivel, NivelAviso.amarillo);
    expect(aviso.zonaId, '663901C');
    expect(aviso.inicio, DateTime.utc(2026, 11, 22, 11));
    expect(aviso.fin, DateTime.utc(2026, 11, 22, 20, 59, 59));
  });

  test('parsea un CAP rojo con varias áreas y usa solo el español', () {
    final avisos = parsearCapAvisos(fixture('aviso_cap_rojo_dos_areas.xml'));

    expect(avisos, hasLength(2));
    expect(avisos.every((aviso) => aviso.nivel == NivelAviso.rojo), isTrue);
    expect(avisos.map((aviso) => aviso.fenomeno), everyElement('Vientos'));
    expect(
      avisos.map((aviso) => aviso.zonaId),
      containsAll(<String>['502501', '502502']),
    );
    expect(avisos.every((aviso) => aviso.poligonos.isNotEmpty), isTrue);
  });

  test('tolera un CAP sin probabilidad', () {
    final avisos = parsearCapAvisos(fixture('aviso_cap_sin_probabilidad.xml'));

    expect(avisos, hasLength(1));
    expect(avisos.single.probabilidad, isEmpty);
    expect(avisos.single.nivel, NivelAviso.naranja);
  });

  test('tolera un área sin polígono y no inventa geometría', () {
    const xml = '''
<alert xmlns="urn:oasis:names:tc:emergency:cap:1.2">
  <identifier>sin-poligono</identifier>
  <info>
    <language>es-ES</language>
    <event>Aviso de nieblas de nivel amarillo</event>
    <severity>Moderate</severity>
    <onset>2026-11-22T09:00:00+01:00</onset>
    <expires>2026-11-22T12:00:00+01:00</expires>
    <parameter>
      <valueName>AEMET-Meteoalerta nivel</valueName>
      <value>amarillo</value>
    </parameter>
    <parameter>
      <valueName>AEMET-Meteoalerta fenomeno</valueName>
      <value>NI;Nieblas</value>
    </parameter>
    <area>
      <areaDesc>Zona sin polígono</areaDesc>
      <geocode>
        <valueName>AEMET-Meteoalerta zona</valueName>
        <value>123456</value>
      </geocode>
    </area>
  </info>
</alert>
''';

    final avisos = parsearCapAvisos(xml);

    expect(avisos, hasLength(1));
    expect(avisos.single.poligonos, isEmpty);
    expect(avisos.single.tieneGeometria, isFalse);
  });

  test('un XML CAP roto lanza FormatException', () {
    expect(
      () => parsearCapAvisos('<alert><info>'),
      throwsA(isA<FormatException>()),
    );
  });
}
