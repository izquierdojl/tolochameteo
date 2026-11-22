import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochameteo/features/estaciones/ui/widgets/rejilla_datos_actuales.dart';

void main() {
  final datos = [
    const DatoActual(icono: Icons.opacity, etiqueta: 'Humedad', valor: '78 %'),
    const DatoActual(icono: Icons.air, etiqueta: 'Viento', valor: 'NE 15 km/h'),
    const DatoActual(icono: Icons.speed, etiqueta: 'Racha', valor: '32 km/h'),
    const DatoActual(
      icono: Icons.water_drop_outlined,
      etiqueta: 'Precipitación',
      valor: '0,2 mm',
    ),
    const DatoActual(icono: Icons.ac_unit, etiqueta: 'Nieve', valor: '0,0 mm'),
    const DatoActual(
      icono: Icons.compress,
      etiqueta: 'Presión',
      valor: '1000 hPa',
    ),
    const DatoActual(
      icono: Icons.visibility_outlined,
      etiqueta: 'Visibilidad',
      valor: '10000 m',
    ),
    const DatoActual(
      icono: Icons.wb_sunny_outlined,
      etiqueta: 'Insolación',
      valor: '1,0 h',
    ),
  ];

  Widget montar({required double ancho}) => MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: ancho,
        child: RejillaDatosActuales(datos: datos),
      ),
    ),
  );

  testWidgets('en móvil usa dos columnas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(montar(ancho: 320));

    final humedad = tester.getTopLeft(
      find.byKey(const ValueKey('dato-Humedad')),
    );
    final viento = tester.getTopLeft(find.byKey(const ValueKey('dato-Viento')));
    final racha = tester.getTopLeft(find.byKey(const ValueKey('dato-Racha')));

    expect(humedad.dy, viento.dy);
    expect(viento.dx, greaterThan(humedad.dx));
    expect(racha.dy, greaterThan(humedad.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('en pantalla ancha usa tres columnas', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(montar(ancho: 600));

    final humedad = tester.getTopLeft(
      find.byKey(const ValueKey('dato-Humedad')),
    );
    final viento = tester.getTopLeft(find.byKey(const ValueKey('dato-Viento')));
    final racha = tester.getTopLeft(find.byKey(const ValueKey('dato-Racha')));
    final precipitacion = tester.getTopLeft(
      find.byKey(const ValueKey('dato-Precipitación')),
    );

    expect(humedad.dy, viento.dy);
    expect(viento.dy, racha.dy);
    expect(precipitacion.dy, greaterThan(humedad.dy));
    expect(tester.takeException(), isNull);
  });
}
