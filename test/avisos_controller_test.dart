import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/api/aemet_avisos_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/core/models/municipio.dart';
import 'package:tolochameteo/core/models/preferencias_avisos.dart';
import 'package:tolochameteo/features/avisos/data/avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/estado_notificaciones_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/notificador_avisos.dart';
import 'package:tolochameteo/features/avisos/data/preferencias_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';

import 'avisos_test_helpers.dart' show avisoAfectadoDemo;
import 'notificaciones_test_helpers.dart';

class RepositorioAvisosFake extends AvisosRepositorio {
  RepositorioAvisosFake() : super(cliente: AemetAvisosCliente());

  int llamadas = 0;
  double? ultimoRadio;
  bool? ultimoForzar;
  AemetError? error;
  ResultadoAvisos resultado = ResultadoAvisos(
    avisos: const [],
    actualizado: DateTime.utc(2026, 11, 22, 9),
    totalAvisosEspana: 3,
  );

  @override
  Future<ResultadoAvisos> cargar({
    required List<Favorito> favoritos,
    required double radioKm,
    bool forzar = false,
  }) async {
    llamadas++;
    ultimoRadio = radioKm;
    ultimoForzar = forzar;
    if (error != null) throw error!;
    return resultado;
  }
}

void main() {
  const municipio = Municipio(
    id: '39075',
    nombre: 'Santander',
    provincia: 'Cantabria',
    comunidad: 'Cantabria',
    latitud: 43.46,
    longitud: -3.81,
  );
  const otro = Municipio(
    id: '28079',
    nombre: 'Madrid',
    provincia: 'Madrid',
    comunidad: 'Madrid',
    latitud: 40.4168,
    longitud: -3.7038,
  );

  late FavoritosController favoritos;
  late RepositorioAvisosFake repositorio;
  late AvisosController controlador;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    favoritos = FavoritosController(repositorio: FavoritosRepositorio());
    await favoritos.cargar();
    repositorio = RepositorioAvisosFake();
    controlador = AvisosController(
      repositorio: repositorio,
      favoritos: favoritos,
      configuracion: ConfiguracionAvisosRepositorio(),
    );
  });

  tearDown(() {
    controlador.dispose();
    favoritos.dispose();
  });

  test('sin favoritos no consulta y queda vacío', () async {
    await controlador.cargar();

    expect(controlador.sinFavoritos, isTrue);
    expect(controlador.avisos, isEmpty);
    expect(controlador.cargado, isTrue);
    expect(repositorio.llamadas, 0);
  });

  test('carga avisos cuando hay favoritos', () async {
    await favoritos.alternarMunicipio(municipio);

    await controlador.cargar();

    expect(controlador.avisos, isEmpty);
    expect(controlador.totalAvisosEspana, 3);
    expect(controlador.error, isNull);
    expect(repositorio.llamadas, greaterThanOrEqualTo(1));
    expect(repositorio.ultimoRadio, 15);
  });

  test('recarga al cambiar los favoritos', () async {
    await favoritos.alternarMunicipio(municipio);
    await controlador.cargar();
    final inicial = repositorio.llamadas;

    await favoritos.alternarMunicipio(otro);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(repositorio.llamadas, greaterThan(inicial));
  });

  test('guarda el radio y vuelve a consultar', () async {
    await favoritos.alternarMunicipio(municipio);
    await controlador.cargar();

    await controlador.cambiarRadio(25);

    expect(controlador.radioKm, 25);
    expect(repositorio.ultimoRadio, 25);
    expect(await ConfiguracionAvisosRepositorio().leerRadio(), 25);
  });

  test('recargar fuerza la consulta', () async {
    await favoritos.alternarMunicipio(municipio);

    await controlador.recargar();

    expect(repositorio.ultimoForzar, isTrue);
  });

  test('expone el error de AEMET sin romper la pantalla', () async {
    await favoritos.alternarMunicipio(municipio);
    repositorio.error = const AemetError(TipoErrorAemet.red);

    await controlador.cargar();

    expect(controlador.error, isNotNull);
    expect(controlador.error, contains('No hay conexión'));
    expect(controlador.cargando, isFalse);
  });

  test('notifica los avisos nuevos después de cargar', () async {
    final notificaciones = NotificacionesFake();
    final preferencias = PreferenciasAvisosRepositorio();
    await preferencias.guardar(
      PreferenciasAvisos.porDefecto().copyWith(notificacionesActivas: true),
    );
    await EstadoNotificacionesRepositorio().guardar(
      const EstadoNotificaciones(baselineHecho: true, niveles: {}),
    );
    final repo = RepositorioAvisosFake()
      ..resultado = ResultadoAvisos(
        avisos: [avisoAfectadoDemo()],
        actualizado: DateTime.utc(2026, 11, 22, 9),
        totalAvisosEspana: 1,
      );
    final conNotificador = AvisosController(
      repositorio: repo,
      favoritos: favoritos,
      configuracion: ConfiguracionAvisosRepositorio(),
      notificador: NotificadorAvisos(
        preferencias: preferencias,
        estado: EstadoNotificacionesRepositorio(),
        notificaciones: notificaciones,
      ),
    );

    await favoritos.alternarMunicipio(municipio);
    await conNotificador.cargar();

    expect(notificaciones.mostradas, hasLength(1));
    conNotificador.dispose();
  });

  test('no vuelve a consultar si acaba de comprobar', () async {
    await favoritos.alternarMunicipio(municipio);
    await controlador.cargar();
    final llamadas = repositorio.llamadas;

    await controlador.comprobarSiToca();

    expect(repositorio.llamadas, llamadas);
  });
}
