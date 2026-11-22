import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_pantalla.dart';

import 'avisos_test_helpers.dart';

Widget montar(AvisosController controlador) => MaterialApp(
  theme: AppTheme.claro,
  home: Scaffold(
    body: ChangeNotifierProvider<AvisosController>.value(
      value: controlador,
      child: AvisosPantalla(alExplorar: () {}),
    ),
  ),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  testWidgets('muestra la carga mientras consulta', (tester) async {
    final espera = Completer<void>();
    final repositorio = RepositorioAvisosFake(espera: espera);
    final controlador = await crearControladorAvisos(repositorio: repositorio);

    await tester.pumpWidget(montar(controlador));
    await tester.pump();

    expect(find.textContaining('Consultando avisos'), findsOneWidget);
    espera.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('muestra el error sin confundirlo con ausencia de avisos', (
    tester,
  ) async {
    final repositorio = RepositorioAvisosFake(
      error: const AemetError(TipoErrorAemet.red),
    );
    final controlador = await crearControladorAvisos(repositorio: repositorio);
    await controlador.cargar();

    await tester.pumpWidget(montar(controlador));

    expect(find.text('No se pudo completar la consulta'), findsOneWidget);
    expect(find.textContaining('No hay conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('muestra el estado vacío sin favoritos', (tester) async {
    final controlador = await crearControladorAvisos(
      repositorio: RepositorioAvisosFake(),
      conFavoritos: false,
    );
    await controlador.cargar();

    await tester.pumpWidget(montar(controlador));

    expect(find.text('Aún no hay favoritos'), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);
  });

  testWidgets('muestra los avisos y abre el detalle', (tester) async {
    final repositorio = RepositorioAvisosFake(resultado: resultadoDemo());
    final controlador = await crearControladorAvisos(repositorio: repositorio);
    await controlador.cargar();

    await tester.pumpWidget(montar(controlador));

    expect(find.text('Costeros'), findsOneWidget);
    expect(find.text('Litoral cántabro'), findsOneWidget);
    expect(find.text('Naranja'), findsOneWidget);
    expect(find.textContaining('Afecta a Santander'), findsOneWidget);

    await tester.tap(find.text('Costeros'));
    await tester.pumpAndSettle();

    expect(find.text('Detalle del aviso'), findsOneWidget);
    expect(find.text('Viento del oeste y olas de 3 m.'), findsOneWidget);
    expect(find.text('Esté preparado y siga la predicción.'), findsOneWidget);
  });

  testWidgets('muestra el total nacional cuando no hay coincidencias', (
    tester,
  ) async {
    final repositorio = RepositorioAvisosFake(
      resultado: resultadoDemo(avisos: const [], totalAvisosEspana: 7),
    );
    final controlador = await crearControladorAvisos(repositorio: repositorio);
    await controlador.cargar();

    await tester.pumpWidget(montar(controlador));

    expect(find.text('Sin avisos para tus favoritos'), findsOneWidget);
    expect(find.textContaining('7 avisos'), findsOneWidget);
  });
}
