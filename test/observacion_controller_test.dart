import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/api/aemet_cliente.dart';
import 'package:tolochameteo/core/api/aemet_error.dart';
import 'package:tolochameteo/core/models/estacion.dart';
import 'package:tolochameteo/core/models/observacion.dart';
import 'package:tolochameteo/core/models/resumen_diario.dart';
import 'package:tolochameteo/core/repositorios/observacion_repositorio.dart';
import 'package:tolochameteo/features/estaciones/ui/observacion_controller.dart';

class RepositorioFalso extends ObservacionRepositorio {
  RepositorioFalso({
    this.observaciones = const [],
    this.diasValidados = const [],
    this.resumen,
    this.errorResumen,
    this.errorObservacion,
  }) : super(api: AemetCliente());

  final List<Observacion> observaciones;
  final List<ObservacionDiaria> diasValidados;
  final ResumenDiarioEstacion? resumen;
  final AemetError? errorResumen;
  final AemetError? errorObservacion;

  @override
  Future<List<Observacion>> estacion(String idema) async {
    if (errorObservacion != null) throw errorObservacion!;
    return observaciones;
  }

  @override
  Future<List<ObservacionDiaria>> climatologia(
    String idema, {
    int dias = 7,
  }) async => diasValidados;

  @override
  Future<ResumenDiarioEstacion> resumenReciente(String idema) async {
    if (errorResumen != null) throw errorResumen!;
    return resumen ?? const ResumenDiarioEstacion(elaborado: null, dias: []);
  }

  @override
  void limpiarCache() {}
}

void main() {
  const estacion = Estacion(
    id: '9569A',
    nombre: 'CALANDA',
    provincia: 'TERUEL',
    comunidad: 'Aragón',
    latitud: 40.94667,
    longitud: -0.23778,
    altitud: 466,
  );

  ObservacionDiaria validado(DateTime fecha) => ObservacionDiaria(
    fecha: fecha,
    indicativo: '9569A',
    nombre: 'CALANDA',
    provincia: 'TERUEL',
  );

  ResumenDiarioDia reciente(DateTime fecha) => ResumenDiarioDia(
    fecha: fecha,
    temperaturaMedia: 15,
    temperaturaMin: 9,
    temperaturaMax: 21,
  );

  test('expone los días recientes posteriores al último validado', () async {
    final controlador = ObservacionController(
      repositorio: RepositorioFalso(
        observaciones: [
          Observacion(
            idema: '9569A',
            ubicacion: 'CALANDA',
            fecha: DateTime(2026, 11, 22, 10),
            temperatura: 12,
          ),
        ],
        diasValidados: [
          for (var i = 12; i <= 18; i++) validado(DateTime(2026, 11, i)),
        ],
        resumen: ResumenDiarioEstacion(
          elaborado: DateTime(2026, 11, 22, 0, 9),
          dias: [
            for (var i = 14; i <= 20; i++) reciente(DateTime(2026, 11, i)),
          ],
        ),
      ),
    );

    await controlador.seleccionar(estacion);

    expect(controlador.observaciones, hasLength(1));
    expect(controlador.climatologia, hasLength(7));
    expect(controlador.diasRecientes.map((dia) => dia.fecha.day), [19, 20]);
    expect(controlador.elaboradoReciente, DateTime(2026, 11, 22, 0, 9));
    expect(controlador.error, isNull);
    expect(controlador.errorResumen, isNull);
    expect(controlador.cargando, isFalse);
  });

  test('el fallo del resumen no sustituye al error principal', () async {
    final controlador = ObservacionController(
      repositorio: RepositorioFalso(
        observaciones: [
          Observacion(
            idema: '9569A',
            ubicacion: 'CALANDA',
            fecha: DateTime(2026, 11, 22, 10),
          ),
        ],
        diasValidados: [
          for (var i = 12; i <= 18; i++) validado(DateTime(2026, 11, i)),
        ],
        errorResumen: const AemetError(TipoErrorAemet.formato),
      ),
    );

    await controlador.seleccionar(estacion);

    expect(controlador.error, isNull);
    expect(controlador.errorResumen, isNotNull);
    expect(controlador.climatologia, hasLength(7));
    expect(controlador.diasRecientes, isEmpty);
    expect(controlador.observaciones, hasLength(1));
  });

  test('mantiene separados el error de observación y el del resumen', () async {
    final controlador = ObservacionController(
      repositorio: RepositorioFalso(
        errorObservacion: const AemetError(TipoErrorAemet.red),
        errorResumen: const AemetError(TipoErrorAemet.formato),
        diasValidados: [validado(DateTime(2026, 11, 18))],
      ),
    );

    await controlador.seleccionar(estacion);

    expect(controlador.error, contains('No hay conexión'));
    expect(controlador.errorResumen, contains('formato'));
    expect(controlador.climatologia, hasLength(1));
    expect(controlador.diasRecientes, isEmpty);
  });
}
