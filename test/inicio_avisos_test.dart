import 'package:flutter_test/flutter_test.dart';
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
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_pantalla.dart';

import 'avisos_test_helpers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('Inicio muestra el resumen de avisos si hay coincidencias', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
    );
    await configuracion.cargar();
    final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
    await favoritos.cargar();
    await favoritos.alternarEstacion(estacionDemo.aEstacion());
    final inicio = InicioController(
      favoritos: favoritos,
      prevision: PrevisionRepositorio(
        api: AemetCliente(),
        xml: AemetXmlCliente(),
      ),
      observacion: ObservacionRepositorio(
        api: AemetCliente(),
        eltiempo: AemetEltiempoCliente(),
      ),
      configuracion: configuracion,
    );
    final avisos = await crearControladorAvisos(
      repositorio: RepositorioAvisosFake(resultado: resultadoDemo()),
    );
    await avisos.cargar();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: configuracion),
          ChangeNotifierProvider.value(value: favoritos),
          ChangeNotifierProvider.value(value: inicio),
          ChangeNotifierProvider.value(value: avisos),
        ],
        child: MaterialApp(
          theme: AppTheme.claro,
          home: Scaffold(
            body: InicioPantalla(
              alVerMunicipio: (_) {},
              alVerEstacion: (_) {},
              alExplorar: (_) {},
              alAjustes: () {},
              alAvisos: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 aviso activo'), findsOneWidget);
    expect(find.text('Nivel naranja · 2 favoritos'), findsOneWidget);
  });

  testWidgets('Inicio no muestra resumen si no hay avisos', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
    );
    await configuracion.cargar();
    final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
    await favoritos.cargar();
    await favoritos.alternarEstacion(estacionDemo.aEstacion());
    final inicio = InicioController(
      favoritos: favoritos,
      prevision: PrevisionRepositorio(
        api: AemetCliente(),
        xml: AemetXmlCliente(),
      ),
      observacion: ObservacionRepositorio(
        api: AemetCliente(),
        eltiempo: AemetEltiempoCliente(),
      ),
      configuracion: configuracion,
    );
    final avisos = await crearControladorAvisos(
      repositorio: RepositorioAvisosFake(
        resultado: resultadoDemo(avisos: const [], totalAvisosEspana: 0),
      ),
    );
    await avisos.cargar();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: configuracion),
          ChangeNotifierProvider.value(value: favoritos),
          ChangeNotifierProvider.value(value: inicio),
          ChangeNotifierProvider.value(value: avisos),
        ],
        child: MaterialApp(
          theme: AppTheme.claro,
          home: Scaffold(
            body: InicioPantalla(
              alVerMunicipio: (_) {},
              alVerEstacion: (_) {},
              alExplorar: (_) {},
              alAjustes: () {},
              alAvisos: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 aviso activo'), findsNothing);
    expect(find.text('Próximo aviso de AEMET'), findsNothing);
  });
}
