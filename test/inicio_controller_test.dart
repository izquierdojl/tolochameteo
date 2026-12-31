import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_eltiempo_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/api/aemet_xml_cliente.dart';
import 'package:tolochameteo/core/models/estacion.dart';
import 'package:tolochameteo/core/models/municipio.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/repositorios/observacion_repositorio.dart';
import 'package:tolochameteo/core/repositorios/prevision_repositorio.dart';
import 'package:tolochameteo/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochameteo/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/inicio/ui/inicio_controller.dart';

const madrid = Municipio(
  id: '28079',
  nombre: 'Madrid',
  provincia: 'Madrid',
  comunidad: 'Comunidad de Madrid',
  latitud: 40.4168,
  longitud: -3.7038,
);

const santaCruz = Municipio(
  id: '38038',
  nombre: 'Santa Cruz de Tenerife',
  provincia: 'Santa Cruz de Tenerife',
  comunidad: 'Canarias',
  latitud: 28.4682,
  longitud: -16.2546,
);

const estacionDemo = Estacion(
  id: '9569A',
  nombre: 'CALANDA',
  provincia: 'Teruel',
  comunidad: 'Aragón',
  latitud: 40.94667,
  longitud: -0.23778,
  altitud: 466,
);

PrevisionMunicipio previsionHoraria(
  String id,
  Map<int, double> temperaturas, {
  DateTime? fecha,
  FuentePrevision fuente = FuentePrevision.xmlPublico,
}) {
  final dia = fecha ?? DateTime(2026, 12, 30);
  return PrevisionMunicipio(
    id: id,
    nombre: id == santaCruz.id ? santaCruz.nombre : madrid.nombre,
    provincia: id == santaCruz.id ? santaCruz.provincia : madrid.provincia,
    fuente: fuente,
    horas: [
      for (final entrada in temperaturas.entries)
        HoraPrevision(
          fechaHora: DateTime(dia.year, dia.month, dia.day, entrada.key),
          codigoCielo: '14',
          descripcionCielo: 'Nuboso',
          temperatura: entrada.value,
          sensacion: entrada.value - 1,
          humedad: 70,
          precipitacion: 0.2,
          probPrecipitacion: 60,
          vientoDireccion: 'NE',
          vientoVelocidad: 15,
          racha: 32,
        ),
    ],
  );
}

class RepositorioPrevisionFalso extends PrevisionRepositorio {
  RepositorioPrevisionFalso()
    : super(api: AemetCliente(), xml: AemetXmlCliente());

  final Map<String, PrevisionMunicipio> diarias = {};
  final Map<String, Future<PrevisionMunicipio> Function()> horarias = {};
  final List<String> llamadasDiarias = [];
  final List<String> llamadasHorarias = [];

  @override
  Future<PrevisionMunicipio> diaria(Municipio municipio) async {
    llamadasDiarias.add(municipio.id);
    return diarias[municipio.id] ??
        PrevisionMunicipio(
          id: municipio.id,
          nombre: municipio.nombre,
          provincia: municipio.provincia,
          fuente: FuentePrevision.xmlPublico,
        );
  }

  @override
  Future<PrevisionMunicipio> horaria(Municipio municipio) async {
    llamadasHorarias.add(municipio.id);
    final funcion = horarias[municipio.id];
    if (funcion != null) return funcion();
    return previsionHoraria(municipio.id, const {});
  }

  @override
  void limpiarCache() {}
}

Future<FavoritosController> crearFavoritos({
  List<Municipio> municipios = const [],
  bool conEstacion = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
  await favoritos.cargar();
  for (final municipio in municipios) {
    await favoritos.alternarMunicipio(municipio);
  }
  if (conEstacion) await favoritos.alternarEstacion(estacionDemo);
  return favoritos;
}

Future<ConfiguracionController> crearConfiguracion(AemetCliente cliente) async {
  final configuracion = ConfiguracionController(
    repositorio: ConfiguracionRepositorio(),
    cliente: cliente,
    apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
  );
  await configuracion.cargar();
  return configuracion;
}

InicioController crearInicio({
  required FavoritosController favoritos,
  required PrevisionRepositorio repositorio,
  required ConfiguracionController configuracion,
  required DateTime Function() reloj,
  AemetCliente? cliente,
}) {
  final api = cliente ?? AemetCliente();
  return InicioController(
    favoritos: favoritos,
    prevision: repositorio,
    observacion: ObservacionRepositorio(
      api: api,
      eltiempo: AemetEltiempoCliente(),
    ),
    configuracion: configuracion,
    reloj: reloj,
  );
}

void main() {
  test(
    'carga la previsión horaria del principal y elige la hora local',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () async =>
            previsionHoraria(madrid.id, {13: 10, 14: 11, 15: 12});
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );

      await inicio.cargar();

      expect(inicio.municipioPrincipal?.id, madrid.id);
      expect(inicio.horaAhora?.temperatura, 11);
      expect(inicio.horaAhora?.hora, 14);
      expect(inicio.cargandoAhora, isFalse);
      expect(inicio.errorAhora, isNull);
      expect(repositorio.llamadasHorarias, [madrid.id]);
    },
  );

  test(
    'Canarias elige su hora oficial aunque el reloj sea peninsular',
    () async {
      final favoritos = await crearFavoritos(municipios: [santaCruz]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[santaCruz.id] = () async =>
            previsionHoraria(santaCruz.id, {12: 20, 13: 21, 14: 22});
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );

      await inicio.cargar();

      expect(inicio.horaAhora?.temperatura, 21);
      expect(inicio.horaAhora?.hora, 13);
    },
  );

  test('muestra el error sin datos cuando falla la primera consulta', () async {
    final favoritos = await crearFavoritos(municipios: [madrid]);
    final configuracion = await crearConfiguracion(AemetCliente());
    final repositorio = RepositorioPrevisionFalso()
      ..horarias[madrid.id] = () async =>
          throw const AemetError(TipoErrorAemet.red);
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );

    await inicio.cargar();

    expect(inicio.horaAhora, isNull);
    expect(inicio.errorAhora, contains('No hay conexión'));
    expect(inicio.cargandoAhora, isFalse);
  });

  test(
    'conserva los datos previos del mismo municipio si falla la actualización',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () async =>
            previsionHoraria(madrid.id, {14: 11});
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );
      await inicio.cargar();
      final previa = inicio.horaAhora;
      expect(previa, isNotNull);

      repositorio.horarias[madrid.id] = () async =>
          throw const AemetError(TipoErrorAemet.red);
      await inicio.actualizarAhora();

      expect(inicio.horaAhora, same(previa));
      expect(inicio.errorAhora, contains('No hay conexión'));
    },
  );

  test('al cambiar de principal descarta los datos anteriores y la respuesta vieja', () async {
    final favoritos = await crearFavoritos(municipios: [madrid, santaCruz]);
    final configuracion = await crearConfiguracion(AemetCliente());
    final esperaMadrid = Completer<PrevisionMunicipio>();
    final repositorio = RepositorioPrevisionFalso();
    repositorio.horarias[madrid.id] = () => esperaMadrid.future;
    repositorio.horarias[santaCruz.id] = () async =>
        previsionHoraria(santaCruz.id, {13: 22});
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );

    final cargaInicial = inicio.cargar();
    await Future<void>.delayed(Duration.zero);
    expect(inicio.cargandoAhora, isTrue);

    await favoritos.elegirPrincipal(favoritos.municipios.last);
    await Future<void>.delayed(Duration.zero);

    expect(inicio.municipioPrincipal?.id, santaCruz.id);
    expect(inicio.previsionAhora?.id, santaCruz.id);
    expect(inicio.horaAhora?.temperatura, 22);

    esperaMadrid.complete(previsionHoraria(madrid.id, {14: 99}));
    await cargaInicial;
    await Future<void>.delayed(Duration.zero);

    expect(inicio.previsionAhora?.id, santaCruz.id);
    expect(inicio.horaAhora?.temperatura, 22);
  });

  test('sin municipios no consulta previsiones horarias ni diarias', () async {
    final favoritos = await crearFavoritos(conEstacion: true);
    final configuracion = await crearConfiguracion(AemetCliente());
    final repositorio = RepositorioPrevisionFalso();
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );

    await inicio.cargar();

    expect(inicio.municipioPrincipal, isNull);
    expect(inicio.horaAhora, isNull);
    expect(inicio.cargandoAhora, isFalse);
    expect(repositorio.llamadasHorarias, isEmpty);
    expect(repositorio.llamadasDiarias, isEmpty);
  });

  test('sin clave usa el XML público para Ahora y las tarjetas', () async {
    final favoritos = await crearFavoritos(municipios: [madrid]);
    final peticiones = <Uri>[];
    final bytesHoraria = File('test/fixtures/prevision_horaria.xml')
        .readAsBytesSync();
    final bytesDiaria = File('test/fixtures/prevision_diaria.xml')
        .readAsBytesSync();
    final xml = AemetXmlCliente(
      clienteHttp: MockClient((peticion) async {
        peticiones.add(peticion.url);
        if (peticion.url.path.contains('localidad_h_')) {
          return http.Response.bytes(bytesHoraria, 200);
        }
        return http.Response.bytes(bytesDiaria, 200);
      }),
    );
    final api = AemetCliente();
    final configuracion = await crearConfiguracion(api);
    final repositorio = PrevisionRepositorio(api: api, xml: xml);
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 11, 21, 13, 30),
      cliente: api,
    );

    await inicio.cargar();

    expect(api.puedeConsultarApi, isFalse);
    expect(inicio.previsionAhora?.fuente, FuentePrevision.xmlPublico);
    expect(inicio.horaAhora?.hora, 14);
    expect(inicio.horaAhora?.temperatura, 12);
    expect(peticiones, hasLength(2));
    expect(peticiones.every((uri) => uri.path.startsWith('/xml/')), isTrue);
  });

  test(
    'actualizarAhora relee la hora con el reloj nuevo sobre la caché',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      var ahora = DateTime.utc(2026, 12, 30, 13, 20);
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () async =>
            previsionHoraria(madrid.id, {14: 11, 15: 12});
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => ahora,
      );
      await inicio.cargar();
      expect(inicio.horaAhora?.hora, 14);

      ahora = DateTime.utc(2026, 12, 30, 14, 5);
      await inicio.actualizarAhora();

      expect(inicio.horaAhora?.hora, 15);
      expect(inicio.horaAhora?.temperatura, 12);
    },
  );

  test(
    'las tarjetas terminan y notifican aunque Ahora siga pendiente',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final espera = Completer<PrevisionMunicipio>();
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () => espera.future;
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );
      var notificadoConTarjetas = false;
      inicio.addListener(() {
        if (!inicio.cargando && inicio.resumenesMunicipios.isNotEmpty) {
          notificadoConTarjetas = true;
        }
      });

      final carga = inicio.cargar();
      await Future<void>.delayed(Duration.zero);

      expect(inicio.cargando, isFalse);
      expect(inicio.resumenesMunicipios, hasLength(1));
      expect(notificadoConTarjetas, isTrue);
      expect(inicio.cargandoAhora, isTrue);
      expect(inicio.horaAhora, isNull);

      espera.complete(previsionHoraria(madrid.id, {14: 11}));
      await carga;

      expect(inicio.cargandoAhora, isFalse);
      expect(inicio.horaAhora?.temperatura, 11);
    },
  );

  test('un fallo no AemetError de Ahora muestra error en español sin afectar a las tarjetas', () async {
    final favoritos = await crearFavoritos(municipios: [madrid]);
    final configuracion = await crearConfiguracion(AemetCliente());
    final repositorio = RepositorioPrevisionFalso()
      ..horarias[madrid.id] = () async =>
          throw const FormatException('respuesta inesperada');
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );

    await inicio.cargar();

    expect(inicio.cargando, isFalse);
    expect(inicio.resumenesMunicipios, hasLength(1));
    expect(inicio.horaAhora, isNull);
    expect(inicio.errorAhora, isNotNull);
    expect(inicio.errorAhora, contains('No se ha podido consultar'));
    expect(inicio.cargandoAhora, isFalse);
  });

  test('al cambiar de principal con datos del primero y el segundo pendiente se limpia Ahora', () async {
    final favoritos = await crearFavoritos(municipios: [madrid, santaCruz]);
    final configuracion = await crearConfiguracion(AemetCliente());
    final esperaSantaCruz = Completer<PrevisionMunicipio>();
    final repositorio = RepositorioPrevisionFalso()
      ..horarias[madrid.id] = () async => previsionHoraria(madrid.id, {14: 11});
    repositorio.horarias[santaCruz.id] = () => esperaSantaCruz.future;
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );
    await inicio.cargar();
    expect(inicio.horaAhora?.temperatura, 11);

    await favoritos.elegirPrincipal(favoritos.municipios.last);
    await Future<void>.delayed(Duration.zero);

    expect(inicio.municipioPrincipal?.id, santaCruz.id);
    expect(inicio.horaAhora, isNull);
    expect(inicio.previsionAhora, isNull);
    expect(inicio.cargandoAhora, isTrue);

    esperaSantaCruz.complete(previsionHoraria(santaCruz.id, {13: 22}));
    await Future<void>.delayed(Duration.zero);

    expect(inicio.cargandoAhora, isFalse);
    expect(inicio.horaAhora?.temperatura, 22);
  });

  test(
    'consultas simultáneas del mismo municipio reutilizan la petición en curso',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final espera = Completer<PrevisionMunicipio>();
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () => espera.future;
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );

      final primera = inicio.cargar();
      await Future<void>.delayed(Duration.zero);
      final segunda = inicio.actualizarAhora();
      await Future<void>.delayed(Duration.zero);

      expect(repositorio.llamadasHorarias, [madrid.id]);

      espera.complete(previsionHoraria(madrid.id, {14: 11}));
      await Future.wait([primera, segunda]);

      expect(inicio.horaAhora?.temperatura, 11);
      expect(inicio.cargandoAhora, isFalse);
    },
  );

  test(
    'recargar fuerza una consulta nueva y descarta la respuesta antigua',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final primero = Completer<PrevisionMunicipio>();
      final segundo = Completer<PrevisionMunicipio>();
      var llamadas = 0;
      final repositorio = RepositorioPrevisionFalso();
      repositorio.horarias[madrid.id] = () {
        llamadas++;
        return llamadas == 1 ? primero.future : segundo.future;
      };
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );

      final cargaInicial = inicio.cargar();
      await Future<void>.delayed(Duration.zero);
      final recarga = inicio.recargar();
      await Future<void>.delayed(Duration.zero);

      expect(repositorio.llamadasHorarias, [madrid.id, madrid.id]);

      primero.complete(previsionHoraria(madrid.id, {14: 99}));
      await cargaInicial;
      segundo.complete(previsionHoraria(madrid.id, {14: 20}));
      await recarga;

      expect(inicio.horaAhora?.temperatura, 20);
      expect(inicio.cargandoAhora, isFalse);
    },
  );

  test('un cambio de clave no reutiliza la consulta en curso y descarta la antigua', () async {
    final favoritos = await crearFavoritos(municipios: [madrid]);
    final configuracion = await crearConfiguracion(AemetCliente());
    final primero = Completer<PrevisionMunicipio>();
    final segundo = Completer<PrevisionMunicipio>();
    var llamadas = 0;
    final repositorio = RepositorioPrevisionFalso();
    repositorio.horarias[madrid.id] = () {
      llamadas++;
      return llamadas == 1 ? primero.future : segundo.future;
    };
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );

    final cargaInicial = inicio.cargar();
    await Future<void>.delayed(Duration.zero);
    await configuracion.guardarApiKey(
      'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
    );
    await Future<void>.delayed(Duration.zero);

    expect(repositorio.llamadasHorarias, [madrid.id, madrid.id]);

    primero.complete(previsionHoraria(madrid.id, {14: 99}));
    await cargaInicial;
    expect(inicio.horaAhora, isNull);

    segundo.complete(previsionHoraria(madrid.id, {14: 21}));
    await Future<void>.delayed(Duration.zero);

    expect(inicio.horaAhora?.temperatura, 21);
    expect(inicio.cargandoAhora, isFalse);
  });

  test('un cambio de servidor no reutiliza la consulta en curso', () async {
    final favoritos = await crearFavoritos(municipios: [madrid]);
    final configuracion = await crearConfiguracion(AemetCliente());
    final primero = Completer<PrevisionMunicipio>();
    final segundo = Completer<PrevisionMunicipio>();
    var llamadas = 0;
    final repositorio = RepositorioPrevisionFalso();
    repositorio.horarias[madrid.id] = () {
      llamadas++;
      return llamadas == 1 ? primero.future : segundo.future;
    };
    final inicio = crearInicio(
      favoritos: favoritos,
      repositorio: repositorio,
      configuracion: configuracion,
      reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
    );

    final cargaInicial = inicio.cargar();
    await Future<void>.delayed(Duration.zero);
    await configuracion.guardarServidor(
      activo: true,
      url: 'https://meteo.test',
      token: 'token-familiar-1234',
    );
    await Future<void>.delayed(Duration.zero);

    expect(repositorio.llamadasHorarias, [madrid.id, madrid.id]);

    primero.complete(previsionHoraria(madrid.id, {14: 99}));
    await cargaInicial;
    segundo.complete(previsionHoraria(madrid.id, {14: 22}));
    await Future<void>.delayed(Duration.zero);

    expect(inicio.horaAhora?.temperatura, 22);
    expect(inicio.cargandoAhora, isFalse);
  });

  test(
    'un cambio de clave con fallo conserva los datos previos de Ahora',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () async =>
            previsionHoraria(madrid.id, {14: 11});
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );
      await inicio.cargar();
      final hora = inicio.horaAhora;
      final prevision = inicio.previsionAhora;
      expect(hora, isNotNull);
      expect(prevision, isNotNull);

      repositorio.horarias[madrid.id] = () async =>
          throw const AemetError(TipoErrorAemet.red);
      await configuracion.guardarApiKey(
        'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ4In0.firma',
      );
      await Future<void>.delayed(Duration.zero);

      expect(inicio.horaAhora, same(hora));
      expect(inicio.previsionAhora, same(prevision));
      expect(inicio.errorAhora, contains('No hay conexión'));
      expect(inicio.cargandoAhora, isFalse);
    },
  );

  test(
    'un cambio de servidor con fallo conserva los datos previos de Ahora',
    () async {
      final favoritos = await crearFavoritos(municipios: [madrid]);
      final configuracion = await crearConfiguracion(AemetCliente());
      final repositorio = RepositorioPrevisionFalso()
        ..horarias[madrid.id] = () async =>
            previsionHoraria(madrid.id, {14: 11});
      final inicio = crearInicio(
        favoritos: favoritos,
        repositorio: repositorio,
        configuracion: configuracion,
        reloj: () => DateTime.utc(2026, 12, 30, 13, 20),
      );
      await inicio.cargar();
      final hora = inicio.horaAhora;
      final prevision = inicio.previsionAhora;
      expect(hora, isNotNull);
      expect(prevision, isNotNull);

      repositorio.horarias[madrid.id] = () async =>
          throw const AemetError(TipoErrorAemet.red);
      await configuracion.guardarServidor(
        activo: true,
        url: 'https://meteo.test',
        token: 'token-familiar-1234',
      );
      await Future<void>.delayed(Duration.zero);

      expect(inicio.horaAhora, same(hora));
      expect(inicio.previsionAhora, same(prevision));
      expect(inicio.errorAhora, contains('No hay conexión'));
      expect(inicio.cargandoAhora, isFalse);
    },
  );
}
