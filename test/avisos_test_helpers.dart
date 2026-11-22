import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/api/aemet_avisos_cliente.dart';
import 'package:tolochameteo/core/models/aviso.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/features/avisos/data/avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';
import 'package:tolochameteo/features/avisos/ui/avisos_controller.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';

const favoritoDemo = Favorito(
  tipo: TipoFavorito.municipio,
  id: '39075',
  nombre: 'Santander',
  provincia: 'Cantabria',
  comunidad: 'Cantabria',
  latitud: 43.46,
  longitud: -3.81,
);

const estacionDemo = Favorito(
  tipo: TipoFavorito.estacion,
  id: '1101',
  nombre: 'Santander aeropuerto',
  provincia: 'Cantabria',
  comunidad: 'Cantabria',
  latitud: 43.43,
  longitud: -3.82,
);

Aviso avisoDemo({
  NivelAviso nivel = NivelAviso.naranja,
  String conProbabilidad = '40%-70%',
}) {
  final ahora = DateTime.now().toUtc();
  return Aviso(
    id: 'aviso-demo',
    zonaId: '663901C',
    zonaNombre: 'Litoral cántabro',
    fenomeno: 'Costeros',
    nivel: nivel,
    inicio: ahora.subtract(const Duration(hours: 1)),
    fin: ahora.add(const Duration(hours: 3)),
    poligonos: const [
      [
        LatLng(43.4, -4.1),
        LatLng(43.6, -4.1),
        LatLng(43.6, -3.7),
        LatLng(43.4, -3.7),
      ],
    ],
    probabilidad: conProbabilidad,
    descripcion: 'Viento del oeste y olas de 3 m.',
    instruccion: 'Esté preparado y siga la predicción.',
    enlace: 'https://www.aemet.es/es/eltiempo/prediccion/avisos',
  );
}

AvisoAfectado avisoAfectadoDemo({NivelAviso nivel = NivelAviso.naranja}) {
  return AvisoAfectado(
    aviso: avisoDemo(nivel: nivel),
    favoritos: const [
      FavoritoAfectado(favorito: favoritoDemo, dentro: true, distanciaKm: 0),
      FavoritoAfectado(favorito: estacionDemo, dentro: false, distanciaKm: 6.4),
    ],
  );
}

ResultadoAvisos resultadoDemo({
  List<AvisoAfectado>? avisos,
  int totalAvisosEspana = 1,
}) => ResultadoAvisos(
  avisos: avisos ?? [avisoAfectadoDemo()],
  actualizado: DateTime.now().toUtc(),
  totalAvisosEspana: totalAvisosEspana,
);

class RepositorioAvisosFake extends AvisosRepositorio {
  RepositorioAvisosFake({this.resultado, this.error, this.espera})
    : super(cliente: AemetAvisosCliente());

  ResultadoAvisos? resultado;
  Object? error;
  Completer<void>? espera;
  int llamadas = 0;

  @override
  Future<ResultadoAvisos> cargar({
    required List<Favorito> favoritos,
    required double radioKm,
    bool forzar = false,
  }) async {
    llamadas++;
    if (espera != null) await espera!.future;
    if (error != null) throw error!;
    return resultado ?? resultadoDemo();
  }
}

Future<AvisosController> crearControladorAvisos({
  required RepositorioAvisosFake repositorio,
  bool conFavoritos = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
  await favoritos.cargar();
  if (conFavoritos) {
    await favoritos.alternarMunicipio(favoritoDemo.aMunicipio());
  }
  final controlador = AvisosController(
    repositorio: repositorio,
    favoritos: favoritos,
    configuracion: ConfiguracionAvisosRepositorio(),
  );
  await controlador.cargarRadio();
  return controlador;
}
