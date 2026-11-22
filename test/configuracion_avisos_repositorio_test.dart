import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochameteo/features/avisos/data/configuracion_avisos_repositorio.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('usa 15 km cuando no hay preferencia', () async {
    final repositorio = ConfiguracionAvisosRepositorio();

    expect(
      await repositorio.leerRadio(),
      ConfiguracionAvisosRepositorio.radioPorDefecto,
    );
  });

  test('guarda y recupera el radio', () async {
    final repositorio = ConfiguracionAvisosRepositorio();

    await repositorio.guardarRadio(25);

    expect(await repositorio.leerRadio(), 25);
  });

  test('limita el radio al rango permitido', () async {
    final repositorio = ConfiguracionAvisosRepositorio();

    await repositorio.guardarRadio(90);
    expect(await repositorio.leerRadio(), 50);

    await repositorio.guardarRadio(-10);
    expect(await repositorio.leerRadio(), 0);
  });
}
