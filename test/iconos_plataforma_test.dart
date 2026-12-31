import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

class _Imagen {
  _Imagen(this.ancho, this.alto, this.pixeles);

  final int ancho;
  final int alto;
  final Uint8List pixeles;

  List<int> pixel(int x, int y) {
    final i = (y * ancho + x) * 4;
    return [pixeles[i], pixeles[i + 1], pixeles[i + 2], pixeles[i + 3]];
  }
}

class _CabeceraPng {
  _CabeceraPng({
    required this.ancho,
    required this.alto,
    required this.profundidad,
    required this.tipoColor,
  });

  final int ancho;
  final int alto;
  final int profundidad;
  final int tipoColor;
}

class _EntradaIco {
  _EntradaIco({
    required this.ancho,
    required this.alto,
    required this.bitsPorPixel,
    required this.tamano,
    required this.desplazamiento,
  });

  final int ancho;
  final int alto;
  final int bitsPorPixel;
  final int tamano;
  final int desplazamiento;
}

_CabeceraPng _cabeceraPng(String ruta) {
  final archivo = File(ruta);
  expect(archivo.existsSync(), isTrue, reason: 'Falta el archivo $ruta');
  final bytes = archivo.readAsBytesSync();
  expect(
    bytes.length >= 29 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47,
    isTrue,
    reason: '$ruta no es un PNG válido',
  );
  final datos = ByteData.sublistView(bytes);
  return _CabeceraPng(
    ancho: datos.getUint32(16),
    alto: datos.getUint32(20),
    profundidad: bytes[24],
    tipoColor: bytes[25],
  );
}

Future<_Imagen> _cargarPng(String ruta) async {
  final archivo = File(ruta);
  expect(archivo.existsSync(), isTrue, reason: 'Falta el archivo $ruta');
  final bytes = await archivo.readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final imagen = frame.image;
  final datos = await imagen.toByteData(format: ui.ImageByteFormat.rawRgba);
  expect(datos, isNotNull, reason: 'No se pudo decodificar $ruta');
  final resultado = _Imagen(
    imagen.width,
    imagen.height,
    datos!.buffer.asUint8List(),
  );
  imagen.dispose();
  codec.dispose();
  return resultado;
}

List<double> _media(
  _Imagen imagen,
  double nx,
  double ny, {
  double radio = 0.02,
}) {
  final cx = (nx * imagen.ancho).round();
  final cy = (ny * imagen.alto).round();
  final r = (imagen.ancho * radio).round().clamp(0, imagen.ancho);
  var rojo = 0.0;
  var verde = 0.0;
  var azul = 0.0;
  var alfa = 0.0;
  var cuenta = 0;
  for (
    var y = (cy - r).clamp(0, imagen.alto - 1);
    y <= (cy + r).clamp(0, imagen.alto - 1);
    y++
  ) {
    for (
      var x = (cx - r).clamp(0, imagen.ancho - 1);
      x <= (cx + r).clamp(0, imagen.ancho - 1);
      x++
    ) {
      final p = imagen.pixel(x, y);
      rojo += p[0];
      verde += p[1];
      azul += p[2];
      alfa += p[3];
      cuenta++;
    }
  }
  return [rojo / cuenta, verde / cuenta, azul / cuenta, alfa / cuenta];
}

List<double> _buscarAzul(
  _Imagen imagen,
  double nx,
  double ny, {
  double radio = 0.035,
}) {
  final cx = (nx * imagen.ancho).round();
  final cy = (ny * imagen.alto).round();
  final r = (imagen.ancho * radio).round().clamp(1, imagen.ancho);
  final candidatos = <List<double>>[];
  for (
    var y = (cy - r).clamp(0, imagen.alto - 1);
    y <= (cy + r).clamp(0, imagen.alto - 1);
    y++
  ) {
    for (
      var x = (cx - r).clamp(0, imagen.ancho - 1);
      x <= (cx + r).clamp(0, imagen.ancho - 1);
      x++
    ) {
      final p = imagen.pixel(x, y);
      if (p[2] > p[0] + 15 && p[2] > p[1] && p[2] > 80) {
        candidatos.add([p[0].toDouble(), p[1].toDouble(), p[2].toDouble()]);
      }
    }
  }
  expect(
    candidatos,
    isNotEmpty,
    reason: 'No se encontraron gotas azules cerca de ($nx, $ny)',
  );
  final suma = [0.0, 0.0, 0.0];
  for (final c in candidatos) {
    suma[0] += c[0];
    suma[1] += c[1];
    suma[2] += c[2];
  }
  return [
    suma[0] / candidatos.length,
    suma[1] / candidatos.length,
    suma[2] / candidatos.length,
  ];
}

double _luminancia(List<double> rgb) =>
    0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];

void _comprobarIconoCompleto(_Imagen imagen, String ruta) {
  final sol = _media(imagen, 44 / 64, 20 / 64);
  expect(
    sol[0] > sol[1] && sol[1] > sol[2] && sol[0] - sol[2] > 50,
    isTrue,
    reason: '$ruta: el sol no se ve ocre (media RGB ${sol.sublist(0, 3)})',
  );

  final nube = _media(imagen, 32 / 64, 38 / 64);
  expect(
    nube[0] > 150 && nube[1] > 160 && nube[2] > 150 && nube[1] >= nube[2],
    isTrue,
    reason: '$ruta: la nube no se ve clara (media RGB ${nube.sublist(0, 3)})',
  );

  final fondo = _media(imagen, 5 / 64, 32 / 64, radio: 0.015);
  final luminanciaFondo = _luminancia(fondo);
  expect(
    luminanciaFondo < 110 && fondo[1] > fondo[0] && fondo[1] > fondo[2],
    isTrue,
    reason:
        '$ruta: el fondo no es verde oscuro (media RGB ${fondo.sublist(0, 3)})',
  );

  final gota = _buscarAzul(imagen, 32.2 / 64, 53 / 64);
  expect(
    gota[2] > gota[0] + 15 && gota[2] > gota[1],
    isTrue,
    reason: '$ruta: las gotas no se ven azules (${gota.sublist(0, 3)})',
  );
}

void _comprobarPrimerPlano(_Imagen imagen, String ruta) {
  final sol = _media(imagen, 45 / 64, 20 / 64);
  expect(
    sol[3] > 200 && sol[0] > sol[1] && sol[1] > sol[2] && sol[0] - sol[2] > 50,
    isTrue,
    reason: '$ruta: el sol no se ve ocre (${sol.sublist(0, 3)})',
  );

  final nube = _media(imagen, 33 / 64, 38 / 64);
  expect(
    nube[3] > 200 && nube[0] > 200 && nube[1] > 200 && nube[2] > 200,
    isTrue,
    reason: '$ruta: la nube no se ve clara (${nube.sublist(0, 3)})',
  );

  final gota = _buscarAzul(imagen, 33.2 / 64, 54 / 64);
  expect(
    gota[2] > gota[0] + 15 && gota[2] > gota[1],
    isTrue,
    reason: '$ruta: las gotas no se ven azules (${gota.sublist(0, 3)})',
  );

  final fondo = _media(imagen, 5 / 64, 32 / 64, radio: 0.015);
  expect(
    fondo[3] < 20,
    isTrue,
    reason: '$ruta: el primer plano debería ser transparente (${fondo[3]})',
  );
}

void _comprobarLuminosidad(_Imagen imagen, String ruta) {
  var suma = 0.0;
  var cuenta = 0;
  for (var y = 0; y < imagen.alto; y++) {
    for (var x = 0; x < imagen.ancho; x++) {
      final p = imagen.pixel(x, y);
      suma += 0.2126 * p[0] + 0.7152 * p[1] + 0.0722 * p[2];
      cuenta++;
    }
  }
  final media = suma / cuenta;
  expect(
    media > 20 && media < 220,
    isTrue,
    reason: '$ruta: luminosidad media anómala ($media)',
  );
}

void _comprobarOpaca(_Imagen imagen, String ruta) {
  for (var y = 0; y < imagen.alto; y++) {
    for (var x = 0; x < imagen.ancho; x++) {
      final alfa = imagen.pixel(x, y)[3];
      if (alfa != 255) {
        fail('$ruta: tiene transparencia en ($x, $y), alfa $alfa');
      }
    }
  }
  final esquina = _media(imagen, 0.02, 0.02, radio: 0.01);
  expect(
    _luminancia(esquina) < 110,
    isTrue,
    reason:
        '$ruta: la esquina no tiene el fondo verde oscuro (${esquina[0]}, '
        '${esquina[1]}, ${esquina[2]})',
  );
}

List<_EntradaIco> _leerIco(String ruta) {
  final archivo = File(ruta);
  expect(archivo.existsSync(), isTrue, reason: 'Falta el archivo $ruta');
  final bytes = archivo.readAsBytesSync();
  final datos = ByteData.sublistView(bytes);
  expect(bytes.length, greaterThanOrEqualTo(6), reason: '$ruta está vacío');
  expect(datos.getUint16(0, Endian.little), 0, reason: '$ruta no es un ICO');
  expect(datos.getUint16(2, Endian.little), 1, reason: '$ruta no es un ICO');
  final cantidad = datos.getUint16(4, Endian.little);
  final entradas = <_EntradaIco>[];
  for (var i = 0; i < cantidad; i++) {
    final base = 6 + i * 16;
    final ancho = bytes[base] == 0 ? 256 : bytes[base];
    final alto = bytes[base + 1] == 0 ? 256 : bytes[base + 1];
    final bits = datos.getUint16(base + 6, Endian.little);
    final tamano = datos.getUint32(base + 8, Endian.little);
    final desplazamiento = datos.getUint32(base + 12, Endian.little);
    expect(
      desplazamiento + tamano <= bytes.length,
      isTrue,
      reason: '$ruta: la entrada ${ancho}x$alto sale del archivo',
    );
    entradas.add(
      _EntradaIco(
        ancho: ancho,
        alto: alto,
        bitsPorPixel: bits,
        tamano: tamano,
        desplazamiento: desplazamiento,
      ),
    );
  }
  expect(entradas.length, cantidad, reason: '$ruta: cabecera ICO incompleta');
  return entradas;
}

_Imagen _decodificarIco(String ruta, _EntradaIco entrada) {
  final bytes = File(ruta).readAsBytesSync();
  final datos = ByteData.sublistView(bytes);
  final base = entrada.desplazamiento;
  expect(
    datos.getUint32(base, Endian.little),
    40,
    reason: '$ruta: la entrada ${entrada.ancho} no es un BITMAPINFOHEADER',
  );
  final ancho = datos.getInt32(base + 4, Endian.little);
  final alto = datos.getInt32(base + 8, Endian.little) ~/ 2;
  final bits = datos.getUint16(base + 14, Endian.little);
  final compresion = datos.getUint32(base + 16, Endian.little);
  expect(
    ancho,
    entrada.ancho,
    reason: '$ruta: ancho incoherente en la entrada ${entrada.ancho}',
  );
  expect(
    alto,
    entrada.alto,
    reason: '$ruta: alto incoherente en la entrada ${entrada.ancho}',
  );
  expect(
    bits,
    32,
    reason: '$ruta: la entrada ${entrada.ancho} debe tener 32 bpp',
  );
  expect(
    compresion,
    0,
    reason: '$ruta: la entrada ${entrada.ancho} debe ser BMP sin compresión',
  );
  final inicio = base + 40;
  expect(
    inicio + ancho * alto * 4 <= bytes.length,
    isTrue,
    reason: '$ruta: los píxeles de ${entrada.ancho} salen del archivo',
  );
  final pixeles = Uint8List(ancho * alto * 4);
  for (var y = 0; y < alto; y++) {
    final fila = (alto - 1 - y) * ancho * 4;
    for (var x = 0; x < ancho; x++) {
      final origen = inicio + fila + x * 4;
      final destino = (y * ancho + x) * 4;
      pixeles[destino] = bytes[origen + 2];
      pixeles[destino + 1] = bytes[origen + 1];
      pixeles[destino + 2] = bytes[origen];
      pixeles[destino + 3] = bytes[origen + 3];
    }
  }
  return _Imagen(ancho, alto, pixeles);
}

String _leerTexto(String ruta) {
  final archivo = File(ruta);
  expect(archivo.existsSync(), isTrue, reason: 'Falta el archivo $ruta');
  return archivo.readAsStringSync();
}

void _comprobarSvgMarca(String contenido, String ruta) {
  const fuenteRuta = 'assets/icons/tolochameteo.svg';
  final fuente = _leerTexto(fuenteRuta);
  final fuenteNormalizada = fuente.toLowerCase();
  expect(
    contenido.trim(),
    isNotEmpty,
    reason: '$ruta: el SVG escalable está vacío',
  );
  expect(
    fuenteNormalizada.contains('url(#fondo)') &&
        fuenteNormalizada.contains('url(#sol)') &&
        fuenteNormalizada.contains('url(#nube)') &&
        fuenteNormalizada.contains('#8fc3de'),
    isTrue,
    reason: '$fuenteRuta: no contiene los elementos y colores de la marca',
  );
  expect(
    contenido,
    fuente,
    reason:
        '$ruta: no coincide con la fuente de marca $fuenteRuta '
        '(falta el sol, la nube, las gotas o el fondo)',
  );
}

String _applicationId() {
  final cmake = _leerTexto('linux/CMakeLists.txt');
  final coincidencia = RegExp(r'set\(APPLICATION_ID\s+"([^"]+)"\)')
      .firstMatch(cmake);
  expect(
    coincidencia,
    isNotNull,
    reason: 'No se encontró APPLICATION_ID en linux/CMakeLists.txt',
  );
  return coincidencia!.group(1)!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('assets de marca', () {
    test(
      'app_icon.png muestra el sol, la nube, las gotas y el fondo',
      () async {
        const ruta = 'assets/branding/app_icon.png';
        final cabecera = _cabeceraPng(ruta);
        expect(cabecera.ancho, 1024, reason: 'Tamaño incorrecto de $ruta');
        expect(cabecera.alto, 1024, reason: 'Tamaño incorrecto de $ruta');
        expect(
          cabecera.profundidad,
          8,
          reason: 'Profundidad incorrecta de $ruta',
        );
        final imagen = await _cargarPng(ruta);
        _comprobarIconoCompleto(imagen, ruta);
      },
    );

    test(
      'app_icon_foreground.png muestra el sol, la nube y gotas azules',
      () async {
        const ruta = 'assets/branding/app_icon_foreground.png';
        final cabecera = _cabeceraPng(ruta);
        expect(cabecera.ancho, 1024, reason: 'Tamaño incorrecto de $ruta');
        expect(cabecera.alto, 1024, reason: 'Tamaño incorrecto de $ruta');
        expect(
          cabecera.profundidad,
          8,
          reason: 'Profundidad incorrecta de $ruta',
        );
        final imagen = await _cargarPng(ruta);
        _comprobarPrimerPlano(imagen, ruta);
      },
    );

    test('Acerca de usa el icono de marca correcto', () {
      final pantalla = _leerTexto(
        'lib/features/configuracion/ui/acerca_de_pantalla.dart',
      );
      expect(
        pantalla.contains('assets/branding/app_icon.png'),
        isTrue,
        reason: 'Acerca de no referencia assets/branding/app_icon.png',
      );
      final pubspec = _leerTexto('pubspec.yaml');
      expect(pubspec.contains('assets/branding/'), isTrue);
      expect(File('assets/branding/app_icon.png').existsSync(), isTrue);
    });
  });

  group('Android', () {
    test('iconos clásicos muestran la marca completa', () async {
      const tamanos = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      };
      for (final entrada in tamanos.entries) {
        final ruta =
            'android/app/src/main/res/mipmap-${entrada.key}/ic_launcher.png';
        final cabecera = _cabeceraPng(ruta);
        expect(
          cabecera.ancho,
          entrada.value,
          reason:
              '$ruta: ancho ${cabecera.ancho}, se esperaba ${entrada.value}',
        );
        expect(
          cabecera.alto,
          entrada.value,
          reason: '$ruta: alto ${cabecera.alto}, se esperaba ${entrada.value}',
        );
        expect(
          cabecera.profundidad,
          8,
          reason: '$ruta: profundidad incorrecta',
        );
        final imagen = await _cargarPng(ruta);
        _comprobarIconoCompleto(imagen, ruta);
      }
    });

    test('primer plano adaptativo muestra sol, nube y gotas azules', () async {
      const tamanos = {
        'mdpi': 108,
        'hdpi': 162,
        'xhdpi': 216,
        'xxhdpi': 324,
        'xxxhdpi': 432,
      };
      for (final entrada in tamanos.entries) {
        final ruta =
            'android/app/src/main/res/drawable-${entrada.key}/'
            'ic_launcher_foreground.png';
        final cabecera = _cabeceraPng(ruta);
        expect(
          cabecera.ancho,
          entrada.value,
          reason:
              '$ruta: ancho ${cabecera.ancho}, se esperaba ${entrada.value}',
        );
        expect(
          cabecera.alto,
          entrada.value,
          reason: '$ruta: alto ${cabecera.alto}, se esperaba ${entrada.value}',
        );
        expect(
          cabecera.profundidad,
          8,
          reason: '$ruta: profundidad incorrecta',
        );
        final imagen = await _cargarPng(ruta);
        _comprobarPrimerPlano(imagen, ruta);
      }
    });

    test('icono adaptativo usa el fondo y el margen de 16 %', () {
      const ruta = 'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml';
      final xml = _leerTexto(ruta);
      expect(
        xml.contains('android:inset="16%"'),
        isTrue,
        reason: '$ruta: falta el margen adaptativo del 16 %',
      );
      expect(
        xml.contains('@drawable/ic_launcher_foreground'),
        isTrue,
        reason: '$ruta: no referencia el primer plano adaptativo',
      );
      expect(
        xml.contains('@color/ic_launcher_background'),
        isTrue,
        reason: '$ruta: no referencia el color de fondo',
      );
      const colores = 'android/app/src/main/res/values/colors.xml';
      expect(
        _leerTexto(colores).toUpperCase().contains('#08100B'),
        isTrue,
        reason: '$colores: el fondo debe ser #08100B',
      );
    });
  });

  group('iOS', () {
    test('iconos sin transparencia con los tamaños de Contents.json', () async {
      const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      final contenido =
          jsonDecode(_leerTexto('$dir/Contents.json')) as Map<String, dynamic>;
      final imagenes = contenido['images'] as List<dynamic>;
      final esperados = <String, int>{};
      for (final item in imagenes) {
        final mapa = item as Map<String, dynamic>;
        final archivo = mapa['filename'] as String;
        final lado = double.parse((mapa['size'] as String).split('x').first);
        final escala = int.parse((mapa['scale'] as String).replaceAll('x', ''));
        final pixeles = (lado * escala).round();
        expect(
          esperados.containsKey(archivo) ? esperados[archivo] : pixeles,
          pixeles,
          reason: '$dir/$archivo: tamaño contradictorio en Contents.json',
        );
        esperados[archivo] = pixeles;
      }
      expect(esperados, isNotEmpty);
      final archivos = Directory(dir)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .map((f) => f.uri.pathSegments.last)
          .toSet();
      expect(
        archivos.difference(esperados.keys.toSet()),
        isEmpty,
        reason: '$dir: hay PNG que no declara Contents.json',
      );
      for (final entrada in esperados.entries) {
        final ruta = '$dir/${entrada.key}';
        final cabecera = _cabeceraPng(ruta);
        expect(
          cabecera.ancho,
          entrada.value,
          reason:
              '$ruta: ancho ${cabecera.ancho}, se esperaba ${entrada.value}',
        );
        expect(
          cabecera.alto,
          entrada.value,
          reason: '$ruta: alto ${cabecera.alto}, se esperaba ${entrada.value}',
        );
        expect(
          cabecera.profundidad,
          8,
          reason: '$ruta: profundidad incorrecta',
        );
        expect(
          cabecera.tipoColor,
          2,
          reason: '$ruta: debería ser RGB opaco sin canal alfa',
        );
        final imagen = await _cargarPng(ruta);
        _comprobarOpaca(imagen, ruta);
        if (entrada.value >= 48) {
          _comprobarIconoCompleto(imagen, ruta);
        } else {
          _comprobarLuminosidad(imagen, ruta);
        }
      }
    });
  });

  group('Web', () {
    test('favicon, iconos estándar y maskable muestran la marca', () async {
      const favicon = 'web/favicon.png';
      final cabeceraFavicon = _cabeceraPng(favicon);
      expect(
        cabeceraFavicon.ancho,
        32,
        reason: 'Tamaño incorrecto de $favicon',
      );
      expect(cabeceraFavicon.alto, 32, reason: 'Tamaño incorrecto de $favicon');
      expect(
        cabeceraFavicon.profundidad,
        8,
        reason: 'Profundidad incorrecta de $favicon',
      );
      _comprobarLuminosidad(await _cargarPng(favicon), favicon);

      const normales = {
        'web/icons/Icon-192.png': 192,
        'web/icons/Icon-512.png': 512,
      };
      for (final entrada in normales.entries) {
        final cabecera = _cabeceraPng(entrada.key);
        expect(
          cabecera.ancho,
          entrada.value,
          reason: '${entrada.key}: tamaño incorrecto',
        );
        expect(
          cabecera.alto,
          entrada.value,
          reason: '${entrada.key}: tamaño incorrecto',
        );
        expect(
          cabecera.profundidad,
          8,
          reason: '${entrada.key}: profundidad incorrecta',
        );
        _comprobarIconoCompleto(await _cargarPng(entrada.key), entrada.key);
      }

      const maskables = {
        'web/icons/Icon-maskable-192.png': 192,
        'web/icons/Icon-maskable-512.png': 512,
      };
      for (final entrada in maskables.entries) {
        final cabecera = _cabeceraPng(entrada.key);
        expect(
          cabecera.ancho,
          entrada.value,
          reason: '${entrada.key}: tamaño incorrecto',
        );
        expect(
          cabecera.alto,
          entrada.value,
          reason: '${entrada.key}: tamaño incorrecto',
        );
        expect(
          cabecera.profundidad,
          8,
          reason: '${entrada.key}: profundidad incorrecta',
        );
        expect(
          cabecera.tipoColor,
          2,
          reason: '${entrada.key}: el maskable debe ser opaco',
        );
        final imagen = await _cargarPng(entrada.key);
        _comprobarOpaca(imagen, entrada.key);
        _comprobarIconoCompleto(imagen, entrada.key);
      }
    });

    test('manifest.json declara iconos existentes y coherentes', () {
      final manifest =
          jsonDecode(_leerTexto('web/manifest.json')) as Map<String, dynamic>;
      final iconos = manifest['icons'] as List<dynamic>;
      final porRuta = <String, Map<String, dynamic>>{};
      for (final icono in iconos) {
        final mapa = icono as Map<String, dynamic>;
        porRuta[mapa['src'] as String] = mapa;
      }
      const esperados = {
        'icons/Icon-192.png': '192x192',
        'icons/Icon-512.png': '512x512',
        'icons/Icon-maskable-192.png': '192x192',
        'icons/Icon-maskable-512.png': '512x512',
      };
      for (final entrada in esperados.entries) {
        final icono = porRuta[entrada.key];
        expect(
          icono,
          isNotNull,
          reason: 'web/manifest.json no declara ${entrada.key}',
        );
        expect(
          icono!['sizes'],
          entrada.value,
          reason: 'web/manifest.json: tamaño incorrecto para ${entrada.key}',
        );
        expect(
          File('web/${entrada.key}').existsSync(),
          isTrue,
          reason: 'Falta web/${entrada.key}',
        );
      }
      expect(porRuta['icons/Icon-maskable-192.png']!['purpose'], 'maskable');
      expect(porRuta['icons/Icon-maskable-512.png']!['purpose'], 'maskable');
    });
  });

  group('Linux', () {
    test('iconos de 16 a 512 px y SVG con la marca', () async {
      final appId = _applicationId();
      const tamanos = [16, 32, 48, 64, 128, 256, 512];
      for (final tam in tamanos) {
        final ruta = 'packaging/linux/iconos/${tam}x$tam/apps/$appId.png';
        final cabecera = _cabeceraPng(ruta);
        expect(
          cabecera.ancho,
          tam,
          reason: '$ruta: ancho ${cabecera.ancho}, falta el tamaño $tam',
        );
        expect(
          cabecera.alto,
          tam,
          reason: '$ruta: alto ${cabecera.alto}, falta el tamaño $tam',
        );
        expect(
          cabecera.profundidad,
          8,
          reason: '$ruta: profundidad incorrecta',
        );
        final imagen = await _cargarPng(ruta);
        if (tam >= 48) {
          _comprobarIconoCompleto(imagen, ruta);
        } else {
          _comprobarLuminosidad(imagen, ruta);
        }
      }
      final svg = File('packaging/linux/iconos/scalable/apps/$appId.svg');
      expect(
        svg.existsSync(),
        isTrue,
        reason: 'Falta el icono vectorial ${svg.path}',
      );
      _comprobarSvgMarca(svg.readAsStringSync(), svg.path);
      expect(
        Directory('packaging/linux/iconos')
            .listSync(recursive: true)
            .where((e) => e.path.contains('1024')),
        isEmpty,
        reason: 'No debe instalarse el tamaño 1024 en Linux',
      );
      expect(
        File('packaging/linux/tolochameteo.png').existsSync(),
        isFalse,
        reason: 'packaging/linux/tolochameteo.png debe estar retirado',
      );
      expect(
        File('packaging/linux/tolochameteo.desktop').existsSync(),
        isFalse,
        reason: 'packaging/linux/tolochameteo.desktop debe estar retirado',
      );
    });

    test('la comprobación del SVG escalable rechaza un SVG sin marca', () {
      expect(
        () => _comprobarSvgMarca(
          '<svg xmlns="http://www.w3.org/2000/svg"></svg>',
          'packaging/linux/iconos/scalable/apps/prueba.svg',
        ),
        throwsA(isA<TestFailure>()),
      );
    });

    test('lanzador coincide con APPLICATION_ID', () {
      final appId = _applicationId();
      final ruta = 'packaging/linux/$appId.desktop';
      final lineas = LineSplitter.split(_leerTexto(ruta)).toList();
      expect(
        lineas.any((l) => l == 'Icon=$appId'),
        isTrue,
        reason: '$ruta: Icon debe ser $appId',
      );
      expect(
        lineas.any((l) => l == 'Exec=tolochameteo'),
        isTrue,
        reason: '$ruta: Exec debe seguir siendo tolochameteo',
      );
      expect(
        lineas.any((l) => l == 'StartupWMClass=$appId'),
        isTrue,
        reason: '$ruta: StartupWMClass debe ser $appId',
      );
      final flatpak = 'packaging/flatpak/$appId.desktop';
      final lineasFlatpak = LineSplitter.split(_leerTexto(flatpak)).toList();
      expect(lineasFlatpak.any((l) => l == 'Icon=$appId'), isTrue);
    });

    test('Flatpak incluye el icono de 512 px con la marca', () async {
      final appId = _applicationId();
      const ruta = 'packaging/flatpak/tolochameteo.png';
      final cabecera = _cabeceraPng(ruta);
      expect(cabecera.ancho, 512, reason: 'Tamaño incorrecto de $ruta');
      expect(cabecera.alto, 512, reason: 'Tamaño incorrecto de $ruta');
      expect(
        cabecera.profundidad,
        8,
        reason: 'Profundidad incorrecta de $ruta',
      );
      final imagen = await _cargarPng(ruta);
      _comprobarIconoCompleto(imagen, ruta);

      final manifiesto = jsonDecode(
        _leerTexto('packaging/flatpak/$appId.json'),
      ) as Map<String, dynamic>;
      expect(manifiesto['app-id'], appId);
      final modulos = manifiesto['modules'] as List<dynamic>;
      final modulo = modulos.first as Map<String, dynamic>;
      final comandos = (modulo['build-commands'] as List<dynamic>)
          .cast<String>()
          .join('\n');
      expect(
        comandos.contains('/app/share/icons/hicolor/512x512/apps/$appId.png'),
        isTrue,
        reason: 'El Flatpak debe instalar el icono de 512 px como $appId.png',
      );
      expect(
        comandos.contains('/app/share/applications/$appId.desktop'),
        isTrue,
        reason: 'El Flatpak debe instalar el lanzador $appId.desktop',
      );
      expect(
        comandos.contains('tolochameteo.png'),
        isTrue,
        reason: 'El manifiesto Flatpak debe usar el icono regenerado',
      );
    });

    test('workflow del .deb y spec RPM instalan lanzador, tamaños y SVG', () {
      final appId = _applicationId();
      final workflow = _leerTexto('.github/workflows/release.yml');
      final spec = _leerTexto('packaging/linux/tolochameteo.spec');
      const tamanos = [16, 32, 48, 64, 128, 256, 512];
      for (final tam in tamanos) {
        final origen = 'packaging/linux/iconos/${tam}x$tam/apps/$appId.png';
        final destino = '/usr/share/icons/hicolor/${tam}x$tam/apps/$appId.png';
        expect(
          workflow.contains(origen),
          isTrue,
          reason: 'release.yml: falta instalar $origen',
        );
        expect(
          workflow.contains(destino),
          isTrue,
          reason: 'release.yml: falta el destino $destino',
        );
        expect(
          spec.contains('%{_sourcedir}/$origen'),
          isTrue,
          reason: 'tolochameteo.spec: falta instalar $origen',
        );
        expect(
          spec.contains(destino),
          isTrue,
          reason: 'tolochameteo.spec: falta el destino $destino',
        );
      }
      final svgOrigen = 'packaging/linux/iconos/scalable/apps/$appId.svg';
      const svgDestino = '/usr/share/icons/hicolor/scalable/apps/';
      expect(workflow.contains(svgOrigen), isTrue);
      expect(workflow.contains('$svgDestino$appId.svg'), isTrue);
      expect(spec.contains('%{_sourcedir}/$svgOrigen'), isTrue);
      expect(spec.contains('$svgDestino$appId.svg'), isTrue);

      final desktopOrigen = 'packaging/linux/$appId.desktop';
      final desktopDestino = '/usr/share/applications/$appId.desktop';
      expect(
        workflow.contains(desktopOrigen),
        isTrue,
        reason: 'release.yml: falta el lanzador $desktopOrigen',
      );
      expect(workflow.contains(desktopDestino), isTrue);
      expect(spec.contains('%{_sourcedir}/$desktopOrigen'), isTrue);
      expect(spec.contains(desktopDestino), isTrue);
      expect(spec.contains('/usr/bin/tolochameteo'), isTrue);

      expect(workflow.contains('1024x1024'), isFalse);
      expect(
        workflow.contains('packaging/linux/tolochameteo.desktop'),
        isFalse,
      );
      expect(workflow.contains('packaging/linux/tolochameteo.png'), isFalse);
      expect(spec.contains('1024x1024'), isFalse);
      expect(spec.contains('packaging/linux/tolochameteo.desktop'), isFalse);
      expect(spec.contains('packaging/linux/tolochameteo.png'), isFalse);
    });

    test('runner asocia la ventana al icono del lanzador', () {
      final codigo = _leerTexto('linux/runner/my_application.cc');
      expect(
        codigo.contains('gtk_window_set_default_icon_name(APPLICATION_ID);'),
        isTrue,
        reason: 'Falta gtk_window_set_default_icon_name(APPLICATION_ID)',
      );
    });
  });

  group('Windows', () {
    test('app_icon.ico incluye todos los tamaños a 8 bits por canal', () {
      const ruta = 'windows/runner/resources/app_icon.ico';
      final entradas = _leerIco(ruta);
      const esperados = [16, 24, 32, 48, 64, 128, 256];
      final porTamano = <int, _EntradaIco>{};
      for (final entrada in entradas) {
        expect(
          entrada.ancho,
          entrada.alto,
          reason:
              '$ruta: la entrada ${entrada.ancho}x${entrada.alto} no es cuadrada',
        );
        porTamano[entrada.ancho] = entrada;
      }
      for (final tam in esperados) {
        final entrada = porTamano[tam];
        expect(
          entrada,
          isNotNull,
          reason: '$ruta: falta el tamaño ${tam}x$tam',
        );
        expect(
          entrada!.bitsPorPixel,
          32,
          reason:
              '$ruta: el tamaño ${tam}x$tam debe tener 8 bits por canal '
              '(32 bpp), tiene ${entrada.bitsPorPixel}',
        );
        expect(
          entrada.tamano,
          greaterThan(0),
          reason: '$ruta: el tamaño ${tam}x$tam está vacío',
        );
        final imagen = _decodificarIco(ruta, entrada);
        if (tam >= 48) {
          _comprobarIconoCompleto(imagen, '$ruta ($tam px)');
        } else {
          _comprobarLuminosidad(imagen, '$ruta ($tam px)');
        }
      }
      expect(
        porTamano.keys.toSet(),
        esperados.toSet(),
        reason: '$ruta: tamaños inesperados ${porTamano.keys}',
      );
    });

    test('MSI quita el icono de los accesos directos y usa AppIcon.ico', () {
      const ruta = 'packaging/windows/tolochameteo.wxs';
      final wxs = _leerTexto(ruta);
      expect(
        wxs.contains('Icon Id="AppIcon.ico"'),
        isTrue,
        reason: '$ruta: falta el recurso Icon AppIcon.ico',
      );
      expect(
        wxs.contains('Property Id="ARPPRODUCTICON" Value="AppIcon.ico"'),
        isTrue,
        reason: '$ruta: ARPPRODUCTICON debe apuntar a AppIcon.ico',
      );
      final accesos = RegExp(r'<Shortcut\b[^>]*>').allMatches(wxs).toList();
      expect(accesos, isNotEmpty, reason: '$ruta: no hay accesos directos');
      for (final acceso in accesos) {
        expect(
          acceso.group(0)!.contains('Icon='),
          isFalse,
          reason: '$ruta: los accesos directos no deben fijar Icon',
        );
      }
      expect(
        wxs.contains('Icon Id="AppIcon"'),
        isFalse,
        reason: '$ruta: queda el recurso AppIcon antiguo',
      );
      final workflow = _leerTexto('.github/workflows/release.yml');
      expect(
        workflow.contains('windows/runner/resources/app_icon.ico'),
        isTrue,
        reason: 'release.yml debe usar windows/runner/resources/app_icon.ico',
      );
      expect(
        File('windows/runner/resources/app_icon.ico').existsSync(),
        isTrue,
      );
      final rc = _leerTexto('windows/runner/Runner.rc');
      expect(rc.contains('resources\\\\app_icon.ico'), isTrue);
    });
  });

  group('Documentación y configuración', () {
    test(
      'pubspec no conserva flutter_launcher_icons y documenta el script',
      () {
        final pubspec = _leerTexto('pubspec.yaml');
        expect(pubspec.contains('flutter_launcher_icons'), isFalse);
        final readme = _leerTexto('assets/branding/README.md');
        expect(readme.contains('scripts/generar_iconos.sh'), isTrue);
        expect(readme.contains('flutter_launcher_icons'), isFalse);
        expect(readme.contains('dart run'), isFalse);
        expect(readme.contains('convert -background'), isFalse);
        final empaquetado = _leerTexto('packaging/README.md');
        expect(
          empaquetado.contains('packaging/linux/tolochameteo.png'),
          isFalse,
        );
        expect(empaquetado.contains('linux/tolochameteo.desktop'), isFalse);
        expect(empaquetado.contains('linux/tolochameteo.png'), isFalse);
        expect(
          empaquetado.contains('com.izquierdojl.tolochameteo.desktop'),
          isTrue,
        );
        final script = _leerTexto('scripts/generar_iconos.sh');
        expect(script.contains('inkscape'), isTrue);
        expect(script.contains('magick'), isTrue);
        expect(script.contains('#08100B'), isTrue);
      },
    );
  });
}
