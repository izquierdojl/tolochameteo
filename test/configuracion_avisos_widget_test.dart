import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';
import 'package:tolochameteo/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_pantalla.dart';

import 'actualizaciones_test_helpers.dart';
import 'avisos_test_helpers.dart';

void main() {
  testWidgets('muestra el radio de avisos y lo guarda al cambiarlo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      cliente: AemetCliente(),
      apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
    );
    await configuracion.cargar();
    final avisos = await crearControladorAvisos(
      repositorio: RepositorioAvisosFake(),
    );
    await avisos.cargar();

    final actualizaciones = await controladorSinActualizaciones();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: configuracion),
          ChangeNotifierProvider.value(value: actualizaciones),
          ChangeNotifierProvider.value(value: avisos),
        ],
        child: MaterialApp(
          theme: AppTheme.claro,
          home: const Scaffold(body: ConfiguracionPantalla()),
        ),
      ),
    );

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Avisos de AEMET'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Avisos de AEMET'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('15 km'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('15 km'), findsOneWidget);

    expect(find.byType(Slider), findsOneWidget);

    await avisos.cambiarRadio(30);
    await tester.pumpAndSettle();

    expect(find.text('30 km'), findsOneWidget);
    expect(avisos.radioKm, 30);
    expect(await ConfiguracionAvisosRepositorio().leerRadio(), 30);
  });
}
