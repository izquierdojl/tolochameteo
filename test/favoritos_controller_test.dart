import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/core/models/estacion.dart';
import 'package:tolochameteo/core/models/favorito.dart';
import 'package:tolochameteo/core/models/municipio.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';

const municipioUno = Municipio(
  id: '28079',
  nombre: 'Madrid',
  provincia: 'Madrid',
  comunidad: 'Comunidad de Madrid',
  latitud: 40.4168,
  longitud: -3.7038,
);

const municipioDos = Municipio(
  id: '38038',
  nombre: 'Santa Cruz de Tenerife',
  provincia: 'Santa Cruz de Tenerife',
  comunidad: 'Canarias',
  latitud: 28.4682,
  longitud: -16.2546,
);

const municipioTres = Municipio(
  id: '44051',
  nombre: 'Calanda',
  provincia: 'Teruel',
  comunidad: 'Aragón',
  latitud: 40.9522,
  longitud: -0.2328,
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

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<FavoritosController> creado() async {
    final controlador = FavoritosController(
      repositorio: FavoritosRepositorio(),
    );
    await controlador.cargar();
    return controlador;
  }

  test('por defecto el principal es el primer municipio favorito', () async {
    final controlador = await creado();
    await controlador.alternarEstacion(estacionDemo);
    await controlador.alternarMunicipio(municipioUno);
    await controlador.alternarMunicipio(municipioDos);

    expect(controlador.municipioPrincipal?.id, municipioUno.id);
  });

  test('sin municipios no hay principal aunque haya estaciones', () async {
    final controlador = await creado();
    await controlador.alternarEstacion(estacionDemo);

    expect(controlador.municipioPrincipal, isNull);
  });

  test('elegir otro municipio lo guarda y sobrevive al reinicio', () async {
    final controlador = await creado();
    await controlador.alternarMunicipio(municipioUno);
    await controlador.alternarMunicipio(municipioDos);
    final prefs = await SharedPreferences.getInstance();
    final antes = prefs.getString('favoritos_v1');

    await controlador.elegirPrincipal(controlador.municipios.last);

    expect(controlador.municipioPrincipal?.id, municipioDos.id);
    expect(prefs.getString('municipio_principal_v1'), municipioDos.id);
    expect(prefs.getString('favoritos_v1'), antes);

    final reiniciado = await creado();
    expect(reiniciado.municipioPrincipal?.id, municipioDos.id);
  });

  test('quitar el principal devuelve el puesto al primer restante', () async {
    final controlador = await creado();
    await controlador.alternarMunicipio(municipioUno);
    await controlador.alternarMunicipio(municipioDos);
    await controlador.alternarMunicipio(municipioTres);
    await controlador.elegirPrincipal(controlador.municipios[1]);
    final prefs = await SharedPreferences.getInstance();

    await controlador.quitar(controlador.municipios[1]);

    expect(controlador.municipioPrincipal?.id, municipioUno.id);
    expect(prefs.getString('municipio_principal_v1'), isNull);
  });

  test(
    'alternar un municipio principal lo quita y borra la elección',
    () async {
      final controlador = await creado();
      await controlador.alternarMunicipio(municipioUno);
      await controlador.alternarMunicipio(municipioDos);
      await controlador.elegirPrincipal(controlador.municipios.last);
      final prefs = await SharedPreferences.getInstance();

      await controlador.alternarMunicipio(municipioDos);

      expect(controlador.municipioPrincipal?.id, municipioUno.id);
      expect(prefs.getString('municipio_principal_v1'), isNull);
    },
  );

  test('un principal guardado no válido usa el primero sin fallar', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.favoritos_v1':
          '[{"tipo":"municipio","id":"28079","nombre":"Madrid",'
          '"provincia":"Madrid","comunidad":"Comunidad de Madrid",'
          '"lat":40.4168,"lon":-3.7038}]',
      'flutter.municipio_principal_v1': '99999',
    });
    final controlador = await creado();

    expect(controlador.municipioPrincipal?.id, municipioUno.id);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('municipio_principal_v1'), isNull);
  });

  test('elegirPrincipal ignora estaciones y municipios no guardados', () async {
    final controlador = await creado();
    await controlador.alternarEstacion(estacionDemo);
    await controlador.alternarMunicipio(municipioUno);

    await controlador.elegirPrincipal(controlador.estaciones.first);
    expect(controlador.municipioPrincipal?.id, municipioUno.id);

    await controlador.elegirPrincipal(Favorito.desdeMunicipio(municipioDos));
    expect(controlador.municipioPrincipal?.id, municipioUno.id);
  });
}
