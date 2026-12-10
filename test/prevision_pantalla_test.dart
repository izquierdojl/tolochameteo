import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tolochameteo/app/theme/app_theme.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/api/aemet_xml_cliente.dart';
import 'package:tolochameteo/core/models/municipio.dart';
import 'package:tolochameteo/core/models/prevision.dart';
import 'package:tolochameteo/core/repositorios/prevision_repositorio.dart';
import 'package:tolochameteo/core/widgets/estados.dart';
import 'package:tolochameteo/features/favoritos/data/favoritos_repositorio.dart';
import 'package:tolochameteo/features/favoritos/ui/favoritos_controller.dart';
import 'package:tolochameteo/features/prevision/ui/prevision_controller.dart';
import 'package:tolochameteo/features/prevision/ui/prevision_pantalla.dart';
import 'package:tolochameteo/features/prevision/ui/widgets/tarjeta_dia.dart';

const municipio = Municipio(
  id: '44051',
  nombre: 'Calanda',
  provincia: 'Teruel',
  comunidad: 'Aragón',
  latitud: 40.9522,
  longitud: -0.2328,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es_ES');
  });

  Widget montar(PrevisionController controlador) {
    final favoritos = FavoritosController(repositorio: FavoritosRepositorio());
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: controlador),
        ChangeNotifierProvider.value(value: favoritos),
      ],
      child: MaterialApp(
        theme: AppTheme.claro,
        home: Scaffold(body: PrevisionPantalla(alExplorar: () {})),
      ),
    );
  }

  testWidgets('muestra siete tarjetas y el pie de fuente', (tester) async {
    final controlador = PrevisionController(
      repositorio: RepositorioPrevisionFake(
        resultadoDiaria: previsionDiaria(),
        resultadoHoraria: previsionHoraria(),
      ),
    );
    await controlador.seleccionar(municipio);

    await tester.pumpWidget(montar(controlador));
    await tester.pumpAndSettle();

    expect(find.text('Previsión'), findsOneWidget);
    expect(find.text('Calanda'), findsNothing);
    expect(find.byType(TarjetaDia), findsNWidgets(7));
    expect(find.text('Hoy'), findsOneWidget);
    expect(find.textContaining('Máx.'), findsNothing);
    expect(find.text('Por periodos'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -2400));
    await tester.pumpAndSettle();

    expect(find.textContaining('AEMET OpenData'), findsOneWidget);
    expect(find.textContaining('Actualizado'), findsOneWidget);
  });

  testWidgets('muestra la carga sin tarjeta de identidad', (tester) async {
    final controlador = PrevisionController(
      repositorio: RepositorioPrevisionFake(colgar: true),
    );
    unawaited(controlador.seleccionar(municipio));

    await tester.pumpWidget(montar(controlador));
    await tester.pump();

    expect(find.text('Previsión'), findsOneWidget);
    expect(find.text('Calanda'), findsNothing);
    expect(find.byType(EstadoCargando), findsOneWidget);
    expect(find.text('Consultando la previsión…'), findsOneWidget);
    expect(find.textContaining('AEMET OpenData'), findsNothing);
  });

  testWidgets('muestra el error en el listado sin tarjeta de identidad', (
    tester,
  ) async {
    final controlador = PrevisionController(
      repositorio: RepositorioPrevisionFake(
        error: const AemetError(TipoErrorAemet.red),
      ),
    );
    await controlador.seleccionar(municipio);

    await tester.pumpWidget(montar(controlador));
    await tester.pumpAndSettle();

    expect(find.text('Previsión'), findsOneWidget);
    expect(find.text('Calanda'), findsNothing);
    expect(find.byType(EstadoError), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.textContaining('AEMET OpenData'), findsNothing);
  });
}

PrevisionMunicipio previsionDiaria() {
  final dias = [
    for (var i = 0; i < 7; i++)
      DiaPrevision(
        fecha: DateTime(2026, 11, 22 + i),
        tempMax: (16 + i).toDouble(),
        tempMin: (6 + i).toDouble(),
        estadoCielo: const [
          PeriodoValor(periodo: '00-24', valor: 14, descripcion: 'Despejado'),
        ],
        probPrecipitacion: const [PeriodoValor(periodo: '00-24', valor: 10)],
        temperaturasHora: const [MuestraTemperatura(hora: 6, valor: 9)],
      ),
  ];
  return PrevisionMunicipio(
    id: municipio.id,
    nombre: municipio.nombre,
    provincia: municipio.provincia,
    fuente: FuentePrevision.opendata,
    elaborado: DateTime.now(),
    dias: dias,
  );
}

PrevisionMunicipio previsionHoraria() => PrevisionMunicipio(
  id: municipio.id,
  nombre: municipio.nombre,
  provincia: municipio.provincia,
  fuente: FuentePrevision.opendata,
  horas: const [],
);

class RepositorioPrevisionFake extends PrevisionRepositorio {
  RepositorioPrevisionFake({
    this.resultadoDiaria,
    this.resultadoHoraria,
    this.error,
    this.colgar = false,
  }) : super(api: AemetCliente(), xml: AemetXmlCliente());

  final PrevisionMunicipio? resultadoDiaria;
  final PrevisionMunicipio? resultadoHoraria;
  final AemetError? error;
  final bool colgar;

  @override
  Future<PrevisionMunicipio> diaria(Municipio municipio) {
    if (error != null) return Future.error(error!);
    if (colgar) return Completer<PrevisionMunicipio>().future;
    return Future.value(resultadoDiaria!);
  }

  @override
  Future<PrevisionMunicipio> horaria(Municipio municipio) {
    if (error != null) return Future.error(error!);
    if (colgar) return Completer<PrevisionMunicipio>().future;
    return Future.value(resultadoHoraria!);
  }
}
