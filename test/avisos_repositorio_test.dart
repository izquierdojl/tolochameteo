import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/api/aemet_avisos_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/features/avisos/data/avisos_repositorio.dart';

String fixture(String nombre) =>
    File('test/fixtures/$nombre').readAsStringSync();

String feedCon({
  String enlace =
      'https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos/cap/'
      'Z_CAP_20261122073907_AFAZ663901COCO2211.xml',
  String titulo = 'Aviso. Nivel naranja. Costeros. Litoral cántabro',
  String resumen =
      'Aviso de costeros de nivel naranja de 08:00 22-11-2026 CET (UTC+1) '
      'a 11:59 22-11-2026 CET (UTC+1).',
}) =>
    '''
<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <updated>2026-11-22T08:02:29+00:00</updated>
  <entry>
    <title>Estado completo de avisos para España</title>
    <summary>Estado completo</summary>
    <link href="https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos/cap/estado.tar.gz"/>
  </entry>
  <entry>
    <title>$titulo</title>
    <summary>$resumen</summary>
    <link href="$enlace"/>
    <updated>2026-11-22T08:02:29+00:00</updated>
  </entry>
</feed>
''';

class ClienteAvisosFake extends AemetAvisosCliente {
  ClienteAvisosFake({
    required this.feed,
    required this.caps,
    this.fallaTar = true,
    this.tarBytes,
  });

  final String feed;
  final Map<String, String> caps;
  final bool fallaTar;
  final List<int>? tarBytes;
  int llamadasFeed = 0;
  int llamadasTar = 0;
  int llamadasCap = 0;

  @override
  Future<FeedAvisos> descargarFeed({String? ifModifiedSince}) async {
    llamadasFeed++;
    return FeedAvisos(
      consultado: DateTime.utc(2026, 11, 22, 9),
      contenido: feed,
      lastModified: 'Sun, 22 Nov 2026 08:02:28 GMT',
    );
  }

  @override
  Future<List<int>> descargarEstadoCompleto(String url) async {
    llamadasTar++;
    if (fallaTar) throw const AemetError(TipoErrorAemet.red);
    return tarBytes ?? const [];
  }

  @override
  Future<String> descargarCap(String url) async {
    llamadasCap++;
    final nombre = url.split('/').last;
    final cap = caps[nombre];
    if (cap == null) throw const AemetError(TipoErrorAemet.noEncontrado);
    return cap;
  }
}

void main() {
  const santander = Favorito(
    tipo: TipoFavorito.municipio,
    id: '39075',
    nombre: 'Santander',
    provincia: 'Cantabria',
    comunidad: 'Cantabria',
    latitud: 43.46,
    longitud: -3.81,
  );
  const interior = Favorito(
    tipo: TipoFavorito.estacion,
    id: '1101',
    nombre: 'Santander aeropuerto',
    provincia: 'Cantabria',
    comunidad: 'Cantabria',
    latitud: 43.30,
    longitud: -3.81,
  );
  const costa = Favorito(
    tipo: TipoFavorito.estacion,
    id: '1102',
    nombre: 'Boyas de Cantabria',
    provincia: 'Cantabria',
    comunidad: 'Cantabria',
    latitud: 43.55,
    longitud: -3.81,
  );

  late String capNaranja;
  setUpAll(() {
    capNaranja = fixture('aviso_cap_naranja.xml');
  });

  test('descarga por fallback y asocia favoritos dentro y cerca', () async {
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: {'Z_CAP_20261122073907_AFAZ663901COCO2211.xml': capNaranja},
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    final resultado = await repositorio.cargar(
      favoritos: const [costa, interior],
      radioKm: 15,
    );

    expect(resultado.avisos, hasLength(1));
    expect(resultado.totalAvisosEspana, 1);
    final afectado = resultado.avisos.single;
    expect(afectado.aviso.nivel.name, 'naranja');
    expect(afectado.favoritos, hasLength(2));
    expect(afectado.favoritos.any((f) => f.dentro), isTrue);
    expect(afectado.favoritos.any((f) => !f.dentro), isTrue);
    expect(cliente.llamadasFeed, 1);
    expect(cliente.llamadasTar, 1);
    expect(cliente.llamadasCap, 1);
  });

  test('extrae el CAP del tar.gz sin pedirlo por separado', () async {
    const nombre = 'Z_CAP_20261122073907_AFAZ663901COCO2211.xml';
    final archivo = Archive()
      ..addFile(
        ArchiveFile(nombre, capNaranja.length, utf8.encode(capNaranja)),
      );
    final tar = GZipEncoder().encode(TarEncoder().encode(archivo));
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: const {},
      fallaTar: false,
      tarBytes: tar,
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    final resultado = await repositorio.cargar(
      favoritos: const [costa],
      radioKm: 15,
    );

    expect(resultado.avisos, hasLength(1));
    expect(cliente.llamadasCap, 0);
  });

  test('un favorito fuera del radio no se asocia', () async {
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: {'Z_CAP_20261122073907_AFAZ663901COCO2211.xml': capNaranja},
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    final resultado = await repositorio.cargar(
      favoritos: const [
        Favorito(
          tipo: TipoFavorito.municipio,
          id: '28079',
          nombre: 'Madrid',
          provincia: 'Madrid',
          comunidad: 'Madrid',
          latitud: 40.4168,
          longitud: -3.7038,
        ),
      ],
      radioKm: 15,
    );

    expect(resultado.avisos, isEmpty);
    expect(resultado.totalAvisosEspana, 1);
  });

  test('un aviso caducado se descarta', () async {
    final caducado = capNaranja
        .replaceAll('2026-11-22', '2020-11-22')
        .replaceAll('2026-11-23', '2020-11-23');
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: {'Z_CAP_20261122073907_AFAZ663901COCO2211.xml': caducado},
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    final resultado = await repositorio.cargar(
      favoritos: const [santander],
      radioKm: 15,
    );

    expect(resultado.avisos, isEmpty);
  });

  test('no duplica el mismo aviso si el feed repite la entrada', () async {
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: {'Z_CAP_20261122073907_AFAZ663901COCO2211.xml': capNaranja},
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    final resultado = await repositorio.cargar(
      favoritos: const [santander],
      radioKm: 15,
    );

    expect(resultado.avisos, hasLength(1));
  });

  test('reutiliza la cache y respeta la recarga forzada', () async {
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: {'Z_CAP_20261122073907_AFAZ663901COCO2211.xml': capNaranja},
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    await repositorio.cargar(favoritos: const [santander], radioKm: 15);
    await repositorio.cargar(favoritos: const [santander], radioKm: 15);
    expect(cliente.llamadasFeed, 1);

    await repositorio.cargar(
      favoritos: const [santander],
      radioKm: 15,
      forzar: true,
    );
    expect(cliente.llamadasFeed, 2);
  });

  test('sin favoritos no asocia avisos pero conserva el total', () async {
    final cliente = ClienteAvisosFake(
      feed: feedCon(),
      caps: {'Z_CAP_20261122073907_AFAZ663901COCO2211.xml': capNaranja},
    );
    final repositorio = AvisosRepositorio(cliente: cliente);

    final resultado = await repositorio.cargar(
      favoritos: const [],
      radioKm: 15,
    );

    expect(resultado.avisos, isEmpty);
    expect(resultado.totalAvisosEspana, 1);
  });
}
