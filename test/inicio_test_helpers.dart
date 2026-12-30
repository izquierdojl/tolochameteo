import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_eltiempo_cliente.dart';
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

const municipioMadrid = Municipio(
  id: '28079',
  nombre: 'Madrid',
  provincia: 'Madrid',
  comunidad: 'Comunidad de Madrid',
  latitud: 40.4168,
  longitud: -3.7038,
);

const municipioSantaCruz = Municipio(
  id: '38038',
  nombre: 'Santa Cruz de Tenerife',
  provincia: 'Santa Cruz de Tenerife',
  comunidad: 'Canarias',
  latitud: 28.4682,
  longitud: -16.2546,
);

const estacionInicioDemo = Estacion(
  id: '9569A',
  nombre: 'CALANDA',
  provincia: 'Teruel',
  comunidad: 'Aragón',
  latitud: 40.94667,
  longitud: -0.23778,
  altitud: 466,
);

PrevisionMunicipio previsionHorariaInicio({
  required String id,
  required String nombre,
  required String provincia,
  required List<HoraPrevision> horas,
  FuentePrevision fuente = FuentePrevision.xmlPublico,
}) => PrevisionMunicipio(
  id: id,
  nombre: nombre,
  provincia: provincia,
  fuente: fuente,
  horas: horas,
);

PrevisionMunicipio previsionDiariaInicio({
  required String id,
  required String nombre,
  required String provincia,
  double? tempMax = 18,
  double? tempMin = 7,
}) => PrevisionMunicipio(
  id: id,
  nombre: nombre,
  provincia: provincia,
  fuente: FuentePrevision.xmlPublico,
  dias: [
    DiaPrevision(
      fecha: DateTime(2026, 12, 30),
      tempMax: tempMax,
      tempMin: tempMin,
      estadoCielo: const [
        PeriodoValor(periodo: '00-24', valor: 14, descripcion: 'Nuboso'),
      ],
    ),
  ],
);

class RepositorioPrevisionInicioFalso extends PrevisionRepositorio {
  RepositorioPrevisionInicioFalso({AemetCliente? api})
    : super(api: api ?? AemetCliente(), xml: AemetXmlCliente());

  final Map<String, PrevisionMunicipio> diarias = {};
  final Map<String, Future<PrevisionMunicipio> Function()> horarias = {};
  final List<String> llamadasDiarias = [];
  final List<String> llamadasHorarias = [];

  @override
  Future<PrevisionMunicipio> diaria(Municipio municipio) async {
    llamadasDiarias.add(municipio.id);
    return diarias[municipio.id] ??
        previsionDiariaInicio(
          id: municipio.id,
          nombre: municipio.nombre,
          provincia: municipio.provincia,
        );
  }

  @override
  Future<PrevisionMunicipio> horaria(Municipio municipio) async {
    llamadasHorarias.add(municipio.id);
    final funcion = horarias[municipio.id];
    if (funcion != null) return funcion();
    return previsionHorariaInicio(
      id: municipio.id,
      nombre: municipio.nombre,
      provincia: municipio.provincia,
      horas: const [],
    );
  }

  @override
  void limpiarCache() {}
}

Future<FavoritosController> crearFavoritosInicio({
  List<Municipio> municipios = const [],
  bool conEstacion = false,
  bool limpiarPreferencias = true,
}) async {
  if (limpiarPreferencias) SharedPreferences.setMockInitialValues({});
  final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
  await favoritos.cargar();
  for (final municipio in municipios) {
    await favoritos.alternarMunicipio(municipio);
  }
  if (conEstacion) await favoritos.alternarEstacion(estacionInicioDemo);
  return favoritos;
}

Future<ConfiguracionController> crearConfiguracionInicio(
  AemetCliente cliente,
) async {
  final configuracion = ConfiguracionController(
    repositorio: ConfiguracionRepositorio(),
    cliente: cliente,
    apiBaseDirecta: 'https://opendata.aemet.es/opendata/api',
  );
  await configuracion.cargar();
  return configuracion;
}

InicioController crearInicioCon({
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
