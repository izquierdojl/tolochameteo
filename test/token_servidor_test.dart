import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_eltiempo_cliente.dart';
import 'package:tolochameteo/core/api/aemet_xml_cliente.dart';
import 'package:tolochameteo/core/repositorios/observacion_repositorio.dart';
import 'package:tolochameteo/core/repositorios/prevision_repositorio.dart';
import 'package:tolochameteo/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_pantalla.dart';
import 'package:tolochameteo/features/estaciones/ui/estaciones_pantalla.dart';
import 'package:tolochameteo/features/estaciones/ui/observacion_controller.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_pantalla.dart';

import 'actualizaciones_test_helpers.dart';
import 'avisos_test_helpers.dart';

const _directa = 'https://opendata.aemet.es/opendata/api';
const _servidor = 'https://meteo.test';
const _token = 'token-familiar-1234';
const _clave = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma';

void main() {
  late List<Uri> peticiones;

  setUpAll(() => initializeDateFormatting('es_ES'));
  setUp(() => peticiones = []);

  AemetCliente crearCliente() => AemetCliente(
    baseUrl: _directa,
    clienteHttp: MockClient((peticion) async {
      peticiones.add(peticion.url);
      return http.Response(jsonEncode({'estado': 404}), 404);
    }),
  );

  Future<ConfiguracionController> crearConfiguracion(
    AemetCliente cliente, {
    Map<String, Object> guardado = const {},
    String base = _directa,
  }) async {
    SharedPreferences.setMockInitialValues(guardado);
    final configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: cliente,
      apiBaseDirecta: base,
      servidorPorDefecto: base == _directa ? _servidor : '',
    );
    await configuracion.cargar();
    return configuracion;
  }

  group('configuración', () {
    test('sin token ni clave no usa el servidor', () async {
      final cliente = crearCliente();
      final config = await crearConfiguracion(cliente);

      expect(config.usarServidor, isTrue);
      expect(config.servidorUrl, _servidor);
      expect(config.faltaTokenServidor, isTrue);
      expect(config.servidorDisponible, isFalse);
      expect(config.puedeConsultarEstaciones, isFalse);
      expect(cliente.puedeConsultarApi, isFalse);
      expect(cliente.baseUrl, _directa);
    });

    test('sin token usa la clave propia directamente con AEMET', () async {
      final cliente = crearCliente();
      final config = await crearConfiguracion(cliente);
      await config.guardarApiKey(_clave);

      expect(config.usarServidor, isTrue);
      expect(config.puedeConsultarEstaciones, isTrue);
      expect(cliente.claveEnServidor, isFalse);
      expect(cliente.apiKey, _clave);
      expect(cliente.baseUrl, _directa);
    });

    test('al guardar el token pasa a usar el servidor', () async {
      final cliente = crearCliente();
      final config = await crearConfiguracion(cliente);
      final guardado = await config.guardarServidor(
        activo: true,
        url: config.servidorUrl,
        token: _token,
      );

      expect(guardado, isTrue);
      expect(config.servidorDisponible, isTrue);
      expect(cliente.claveEnServidor, isTrue);
      expect(cliente.baseUrl, '$_servidor/aemet-api');
      expect(cliente.token, _token);
    });

    test('conserva el token guardado al actualizar la app', () async {
      final cliente = crearCliente();
      final config = await crearConfiguracion(
        cliente,
        guardado: {
          'servidor_activo': true,
          'servidor_url': _servidor,
          'servidor_token': _token,
        },
      );

      expect(config.servidorDisponible, isTrue);
      expect(cliente.token, _token);
    });

    test('la web del mismo origen sigue pidiendo el token', () async {
      final cliente = crearCliente();
      final config = await crearConfiguracion(cliente, base: '/aemet-api');

      expect(config.servidorDisponible, isTrue);
      expect(config.faltaTokenServidor, isTrue);
      expect(cliente.claveEnServidor, isTrue);
    });

    test('probar sin token lo indica y no hace peticiones', () async {
      final config = await crearConfiguracion(crearCliente());

      expect(await config.probarServidor(), isFalse);
      expect(config.mensajeServidor, contains('Falta el token'));
      expect(
        await config.guardarServidor(activo: true, url: _servidor, token: ' '),
        isFalse,
      );
      expect(config.mensajeServidor, contains('Falta el token'));
      expect(peticiones, isEmpty);
    });
  });

  testWidgets('Ajustes deja usar la clave propia si falta el token', (
    tester,
  ) async {
    final config = await crearConfiguracion(crearCliente());
    final avisos = await crearControladorAvisos(
      repositorio: RepositorioAvisosFake(),
    );
    final actualizaciones = await controladorSinActualizaciones();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: config),
          ChangeNotifierProvider.value(value: actualizaciones),
          ChangeNotifierProvider.value(value: avisos),
        ],
        child: MaterialApp(
          theme: AppTheme.claro,
          home: const Scaffold(body: ConfiguracionPantalla()),
        ),
      ),
    );

    expect(find.text('Clave de API'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Falta el token'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Activo'), findsNothing);
  });

  testWidgets('Estaciones e Inicio explican las opciones sin llamar al proxy', (
    tester,
  ) async {
    final cliente = crearCliente();
    final config = await crearConfiguracion(cliente);
    final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
    await favoritos.cargar();
    await favoritos.alternarEstacion(estacionDemo.aEstacion());
    final observacion = ObservacionRepositorio(
      api: cliente,
      eltiempo: AemetEltiempoCliente(),
    );
    final avisos = await crearControladorAvisos(
      repositorio: RepositorioAvisosFake(
        resultado: resultadoDemo(avisos: const [], totalAvisosEspana: 0),
      ),
    );
    final inicio = InicioController(
      favoritos: favoritos,
      prevision: PrevisionRepositorio(api: cliente, xml: AemetXmlCliente()),
      observacion: observacion,
      configuracion: config,
    );

    Widget montar(Widget pantalla) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: config),
        ChangeNotifierProvider.value(value: favoritos),
        ChangeNotifierProvider.value(value: avisos),
        ChangeNotifierProvider.value(value: inicio),
        ChangeNotifierProvider(
          create: (_) => ObservacionController(repositorio: observacion),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.claro,
        home: Scaffold(body: pantalla),
      ),
    );

    await tester.pumpWidget(
      montar(EstacionesPantalla(alExplorar: () {}, alAjustes: () {})),
    );
    await tester.pumpAndSettle();
    expect(find.text('Clave de AEMET necesaria'), findsOneWidget);
    expect(find.textContaining('token de un servidor central'), findsOneWidget);
    expect(find.text('Token del servidor necesario'), findsNothing);

    await tester.pumpWidget(
      montar(
        InicioPantalla(
          alVerMunicipio: (_) {},
          alVerEstacion: (_) {},
          alExplorar: (_) {},
          alAjustes: () {},
          alAvisos: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Estaciones sin clave de AEMET'), findsOneWidget);
    expect(peticiones, isEmpty);
  });
}
