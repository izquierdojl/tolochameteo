import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/servicios/notificaciones.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/avisos/ui/notificaciones_avisos_controller.dart';
import 'package:tolochameteo/features/avisos/ui/notificaciones_avisos_pantalla.dart';

import 'avisos_test_helpers.dart';
import 'notificaciones_test_helpers.dart';

void main() {
  late NotificacionesFake notificaciones;
  late SegundoPlanoFake segundoPlano;
  late NotificacionesAvisosController controlador;
  late AvisosController avisos;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    notificaciones = NotificacionesFake();
    segundoPlano = SegundoPlanoFake();
    controlador = NotificacionesAvisosController(
      preferencias: PreferenciasAvisosRepositorio(),
      notificaciones: notificaciones,
      segundoPlano: segundoPlano,
    );
    await controlador.cargar();
    avisos = await crearControladorAvisos(repositorio: RepositorioAvisosFake());
  });

  tearDown(() {
    controlador.dispose();
    avisos.dispose();
  });

  Widget montar() => MultiProvider(
    providers: [
      ChangeNotifierProvider<NotificacionesAvisosController>.value(
        value: controlador,
      ),
      ChangeNotifierProvider<AvisosController>.value(value: avisos),
    ],
    child: MaterialApp(
      theme: AppTheme.claro,
      home: const NotificacionesAvisosPantalla(),
    ),
  );

  testWidgets('muestra los controles y activa las notificaciones', (
    tester,
  ) async {
    await tester.pumpWidget(montar());

    expect(find.text('Notificaciones del sistema'), findsOneWidget);
    expect(find.text('Permiso concedido'), findsOneWidget);
    expect(find.text('Nivel mínimo'), findsOneWidget);
    expect(find.text('Incluir avisos cercanos'), findsOneWidget);
    expect(find.text('Comprobar en segundo plano'), findsOneWidget);

    await tester.tap(find.text('Notificaciones del sistema'));
    await tester.pumpAndSettle();

    expect(controlador.notificacionesActivas, isTrue);
    expect(notificaciones.inicializada, isFalse);

    await tester.tap(find.text('Rojo'));
    await tester.pumpAndSettle();
    expect(controlador.nivelMinimo, NivelAviso.rojo);

    await tester.tap(find.text('Incluir avisos cercanos'));
    await tester.pumpAndSettle();
    expect(controlador.notificarCercanos, isTrue);

    await tester.tap(find.text('Comprobar en segundo plano'));
    await tester.pumpAndSettle();
    expect(controlador.segundoPlano, isTrue);
    expect(segundoPlano.activo, isTrue);
  });

  testWidgets('muestra el permiso denegado y no activa', (tester) async {
    notificaciones
      ..permiso = EstadoPermisoNotificaciones.denegado
      ..permisoAlSolicitar = EstadoPermisoNotificaciones.denegado;
    await controlador.cargar();

    await tester.pumpWidget(montar());
    expect(find.textContaining('Permiso denegado'), findsOneWidget);

    await tester.tap(find.text('Notificaciones del sistema'));
    await tester.pumpAndSettle();

    expect(controlador.notificacionesActivas, isFalse);
    expect(find.textContaining('No se concedió'), findsOneWidget);
  });
}
