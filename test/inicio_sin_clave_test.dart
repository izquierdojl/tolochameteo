import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/app/shell/shell_pantalla.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_xml_cliente.dart';
import 'package:tolochameteo/core/repositorios/prevision_repositorio.dart';
import 'package:tolochameteo/core/servicios/actualizaciones.dart';
import 'package:tolochameteo/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/avisos/ui/notificaciones_avisos_controller.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/seccion_ahora.dart';
import 'package:tolochameteo/features/inicio/ui/widgets/tarjeta_municipio_inicio.dart';

import 'actualizaciones_test_helpers.dart';
import 'avisos_test_helpers.dart';
import 'inicio_test_helpers.dart';
import 'notificaciones_test_helpers.dart';

Map<String, Object> _horaXml(
  int hora, {
  required double temperatura,
  double? sensacion,
  int humedad = 60,
  double precipitacion = 0,
  int probabilidad = 0,
  String direccion = 'N',
  double velocidad = 10,
  double racha = 20,
  String cielo = 'Nuboso',
  String codigo = '14',
}) => {
  'hora': hora,
  'temperatura': temperatura,
  'sensacion': sensacion ?? temperatura - 1,
  'humedad': humedad,
  'precipitacion': precipitacion,
  'probabilidad': probabilidad,
  'direccion': direccion,
  'velocidad': velocidad,
  'racha': racha,
  'cielo': cielo,
  'codigo': codigo,
};

String _xmlHoraria({
  required String id,
  required String nombre,
  required String provincia,
  required List<Map<String, Object>> horas,
}) {
  final buffer = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<root id="$id"><nombre>$nombre</nombre><provincia>$provincia</provincia>'
    '<elaborado>2026-12-30T12:00:00</elaborado>'
    '<prediccion><dia fecha="2026-12-30">',
  );
  for (final hora in horas) {
    final periodo = hora['hora'];
    buffer
      ..write(
        '<estado_cielo periodo="$periodo" descripcion="${hora['cielo']}">'
        '${hora['codigo']}</estado_cielo>',
      )
      ..write(
        '<precipitacion periodo="$periodo">${hora['precipitacion']}'
        '</precipitacion>',
      )
      ..write(
        '<prob_precipitacion periodo="$periodo">${hora['probabilidad']}'
        '</prob_precipitacion>',
      )
      ..write(
        '<temperatura periodo="$periodo">${hora['temperatura']}</temperatura>',
      )
      ..write(
        '<sens_termica periodo="$periodo">${hora['sensacion']}</sens_termica>',
      )
      ..write(
        '<humedad_relativa periodo="$periodo">${hora['humedad']}'
        '</humedad_relativa>',
      )
      ..write(
        '<viento periodo="$periodo"><direccion>${hora['direccion']}</direccion>'
        '<velocidad>${hora['velocidad']}</velocidad></viento>',
      )
      ..write('<racha_max periodo="$periodo">${hora['racha']}</racha_max>');
  }
  buffer.write('</dia></prediccion></root>');
  return buffer.toString();
}

String _xmlDiaria({
  required String id,
  required String nombre,
  required String provincia,
}) =>
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<root id="$id"><nombre>$nombre</nombre><provincia>$provincia</provincia>'
    '<elaborado>2026-12-30T12:00:00</elaborado><prediccion>'
    '<dia fecha="2026-12-30">'
    '<estado_cielo periodo="00-24" descripcion="Nuboso">14</estado_cielo>'
    '<prob_precipitacion periodo="00-24">60</prob_precipitacion>'
    '<viento periodo="00-24"><direccion>NE</direccion>'
    '<velocidad>15</velocidad></viento>'
    '<temperatura><maxima>30</maxima><minima>15</minima></temperatura>'
    '</dia></prediccion></root>';

class _EntornoXml {
  bool sinConexion = false;
  final peticiones = <Uri>[];

  final municipios = <String, Map<String, String>>{
    municipioMadrid.id: {
      'nombre': municipioMadrid.nombre,
      'provincia': municipioMadrid.provincia,
    },
    municipioSantaCruz.id: {
      'nombre': municipioSantaCruz.nombre,
      'provincia': municipioSantaCruz.provincia,
    },
  };

  final horas = <String, List<Map<String, Object>>>{
    municipioMadrid.id: [
      _horaXml(13, temperatura: 10),
      _horaXml(
        14,
        temperatura: 18,
        sensacion: 17,
        humedad: 78,
        precipitacion: 0.2,
        probabilidad: 60,
        direccion: 'NE',
        velocidad: 15,
        racha: 32,
        cielo: 'Nuboso',
      ),
      _horaXml(15, temperatura: 20),
    ],
    municipioSantaCruz.id: [
      _horaXml(12, temperatura: 20),
      _horaXml(
        13,
        temperatura: 22,
        sensacion: 23,
        humedad: 55,
        precipitacion: 0,
        probabilidad: 10,
        direccion: 'N',
        velocidad: 20,
        racha: 40,
        cielo: 'Despejado',
        codigo: '11',
      ),
      _horaXml(14, temperatura: 99),
    ],
  };

  late final MockClient xml = MockClient((peticion) async {
    peticiones.add(peticion.url);
    if (sinConexion) throw http.ClientException('Sin conexión');
    final archivo = peticion.url.pathSegments.last;
    final coincidencia = RegExp(r'^localidad(?:_h)?_(\d+)\.xml$')
        .firstMatch(archivo);
    final id = coincidencia?.group(1);
    final municipio = municipios[id];
    if (id == null || municipio == null) {
      return http.Response('', 404);
    }
    final contenido = archivo.startsWith('localidad_h_')
        ? _xmlHoraria(
            id: id,
            nombre: municipio['nombre']!,
            provincia: municipio['provincia']!,
            horas: horas[id]!,
          )
        : _xmlDiaria(
            id: id,
            nombre: municipio['nombre']!,
            provincia: municipio['provincia']!,
          );
    return http.Response.bytes(utf8.encode(contenido), 200);
  });

  AemetCliente _crearApi() => AemetCliente(
    clienteHttp: MockClient((peticion) async {
      fail('Sin clave no se debe consultar OpenData: ${peticion.url}');
    }),
  );

  Future<Widget> crearApp({required bool limpiarPreferencias}) async {
    final favoritos = await crearFavoritosInicio(
      municipios: limpiarPreferencias
          ? [municipioMadrid, municipioSantaCruz]
          : const [],
      limpiarPreferencias: limpiarPreferencias,
    );
    final api = _crearApi();
    final configuracion = await crearConfiguracionInicio(api);
    final repositorio = PrevisionRepositorio(
      api: api,
      xml: AemetXmlCliente(clienteHttp: xml),
    );
    final inicio = crearInicioCon(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      cliente: api,
    );
    final avisos = AvisosController(
      repositorio: RepositorioAvisosFake(
        resultado: resultadoDemo(avisos: const [], totalAvisosEspana: 0),
      ),
      favoritos: favoritos,
      configuracion: ConfiguracionAvisosRepositorio(),
    );
    await avisos.cargarRadio();
    await avisos.cargar();
    final notificaciones = NotificacionesAvisosController(
      preferencias: PreferenciasAvisosRepositorio(),
      notificaciones: NotificacionesFake(),
      segundoPlano: SegundoPlanoFake(),
    );
    await notificaciones.cargar();
    final actualizaciones = await EntornoActualizaciones(
      modo: ModoActualizacion.ninguno,
    ).crear();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ConfiguracionController>.value(
          value: configuracion,
        ),
        ChangeNotifierProvider<FavoritosController>.value(value: favoritos),
        ChangeNotifierProvider<InicioController>.value(value: inicio),
        ChangeNotifierProvider<AvisosController>.value(value: avisos),
        ChangeNotifierProvider<NotificacionesAvisosController>.value(
          value: notificaciones,
        ),
        ChangeNotifierProvider<ActualizacionesController>.value(
          value: actualizaciones,
        ),
      ],
      child: MaterialApp(theme: AppTheme.claro, home: const ShellPantalla()),
    );
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets(
    'sin clave muestra Ahora con dos municipios, cambia de principal, persiste y explica la falta de conexión',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(420, 1400);
      addTearDown(tester.view.reset);
      final entorno = _EntornoXml();
      Finder enAhora(Finder finder) =>
          find.descendant(of: find.byType(SeccionAhora), matching: finder);

      await tester.pumpWidget(
        await entorno.crearApp(limpiarPreferencias: true),
      );
      await tester.pumpAndSettle();

      expect(enAhora(find.text('Previsión de las 14:00')), findsOneWidget);
      expect(enAhora(find.text('18°')), findsOneWidget);
      expect(enAhora(find.text('Sens. 17°')), findsOneWidget);
      expect(enAhora(find.text('60 % · 0,2 mm')), findsOneWidget);
      expect(enAhora(find.text('NE 15 km/h')), findsOneWidget);
      expect(enAhora(find.text('Racha 32 km/h')), findsOneWidget);
      expect(enAhora(find.text('Hum. 78 %')), findsOneWidget);
      expect(find.text('99°'), findsNothing);
      expect(
        entorno.peticiones.every((uri) => uri.path.startsWith('/xml/')),
        isTrue,
      );

      final chincheta = find.byIcon(Icons.push_pin_outlined);
      expect(chincheta, findsOneWidget);
      await tester.ensureVisible(chincheta);
      await tester.tap(chincheta);
      await tester.pumpAndSettle();

      expect(enAhora(find.text('Previsión de las 13:00')), findsOneWidget);
      expect(enAhora(find.text('22°')), findsOneWidget);
      expect(enAhora(find.text('Sens. 23°')), findsOneWidget);
      expect(enAhora(find.text('10 %')), findsOneWidget);
      expect(enAhora(find.text('N 20 km/h')), findsOneWidget);
      expect(enAhora(find.text('Racha 40 km/h')), findsOneWidget);
      expect(enAhora(find.text('Hum. 55 %')), findsOneWidget);
      expect(find.text('Previsión de las 14:00'), findsNothing);
      expect(find.text('99°'), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('municipio_principal_v1'), municipioSantaCruz.id);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        await entorno.crearApp(limpiarPreferencias: false),
      );
      await tester.pumpAndSettle();

      expect(enAhora(find.text('Previsión de las 13:00')), findsOneWidget);
      expect(enAhora(find.text('22°')), findsOneWidget);
      expect(find.byIcon(Icons.push_pin), findsOneWidget);

      entorno.sinConexion = true;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        await entorno.crearApp(limpiarPreferencias: false),
      );
      await tester.pumpAndSettle();

      expect(enAhora(find.textContaining('No hay conexión')), findsOneWidget);
      expect(find.byType(TarjetaMunicipioInicio), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );
}
