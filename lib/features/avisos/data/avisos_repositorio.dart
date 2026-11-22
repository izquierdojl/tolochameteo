import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/api/aemet_avisos_cliente.dart';
import '../../../core/api/aemet_error.dart';
import '../../../core/api/avisos_parser.dart';
import '../../../core/api/codificacion.dart';
import '../../../core/models/aviso.dart';
import '../../../core/models/favorito.dart';
import '../../../core/servicios/geo_avisos.dart';
import '../../../core/utilidades/cache.dart';

class ResultadoAvisos {
  const ResultadoAvisos({
    required this.avisos,
    required this.actualizado,
    required this.totalAvisosEspana,
  });

  final List<AvisoAfectado> avisos;
  final DateTime actualizado;
  final int totalAvisosEspana;

  bool get vacio => avisos.isEmpty;

  List<AvisoAfectado> activosEn(DateTime ahora) =>
      avisos.where((aviso) => aviso.aviso.activoEn(ahora)).toList();

  List<AvisoAfectado> proximosEn(DateTime ahora) =>
      avisos.where((aviso) => aviso.aviso.proximoEn(ahora)).toList();

  List<AvisoAfectado> get activos => activosEn(DateTime.now().toUtc());

  List<AvisoAfectado> get proximos => proximosEn(DateTime.now().toUtc());

  NivelAviso? get nivelMaximo {
    NivelAviso? maximo;
    for (final aviso in avisos) {
      if (maximo == null || aviso.aviso.nivel.prioridad > maximo.prioridad) {
        maximo = aviso.aviso.nivel;
      }
    }
    return maximo;
  }
}

class AvisosRepositorio {
  AvisosRepositorio({required AemetAvisosCliente cliente}) : _cliente = cliente;

  static const _duracionCache = Duration(minutes: 5);

  final AemetAvisosCliente _cliente;
  final CacheTemporal<_EstadoAvisos> _cache = CacheTemporal(
    duracion: _duracionCache,
  );
  String? _ultimoLastModified;

  Future<ResultadoAvisos> cargar({
    required List<Favorito> favoritos,
    required double radioKm,
    bool forzar = false,
  }) async {
    if (forzar) _cache.limpiar();
    final estado = _cache.obtener('avisos') ?? await _descargar();
    final ahora = DateTime.now().toUtc();
    final coincidencias = _coincidencias(
      estado.avisos.where((aviso) => aviso.fin.isAfter(ahora)).toList(),
      favoritos,
      radioKm,
    );
    return ResultadoAvisos(
      avisos: coincidencias,
      actualizado: estado.actualizado,
      totalAvisosEspana: estado.totalAvisosEspana,
    );
  }

  void limpiarCache() {
    _cache.limpiar();
    _ultimoLastModified = null;
  }

  Future<_EstadoAvisos> _descargar() async {
    var feed = await _cliente.descargarFeed(
      ifModifiedSince: _ultimoLastModified,
    );
    if (feed.noModificado) {
      feed = await _cliente.descargarFeed();
      _ultimoLastModified = feed.lastModified ?? _ultimoLastModified;
    }

    final contenido = feed.contenido;
    if (contenido == null || contenido.trim().isEmpty) {
      throw const AemetError(TipoErrorAemet.formato);
    }

    late final FeedAvisosParseado parseado;
    try {
      parseado = parsearFeedAvisos(contenido);
    } on FormatException {
      throw const AemetError(TipoErrorAemet.formato);
    }

    _ultimoLastModified = feed.lastModified ?? _ultimoLastModified;
    if (parseado.avisos.isEmpty) {
      final estado = _EstadoAvisos(
        avisos: const [],
        actualizado: parseado.actualizado ?? feed.consultado,
        totalAvisosEspana: 0,
      );
      _cache.guardar('avisos', estado);
      return estado;
    }

    final caps = <String, String>{};
    final urlEstado = parseado.estadoCompletoUrl;
    if (urlEstado != null && urlEstado.isNotEmpty) {
      try {
        caps.addAll(
          await _extraerCaps(
            await _cliente.descargarEstadoCompleto(urlEstado),
            parseado.avisos,
          ),
        );
      } on AemetError {
        // Si el tar falla, se intenta el fallback por CAP.
      } catch (_) {
        // Un tar corrupto no debe impedir el fallback.
      }
    }

    AemetError? ultimoError;
    final faltantes = parseado.avisos
        .where((entrada) => !caps.containsKey(_nombreArchivo(entrada.enlace)))
        .toList();
    for (var i = 0; i < faltantes.length; i += 4) {
      final lote = faltantes.skip(i).take(4);
      await Future.wait(
        lote.map((entrada) async {
          try {
            caps[_nombreArchivo(entrada.enlace)] = await _cliente.descargarCap(
              entrada.enlace,
            );
          } on AemetError catch (error) {
            ultimoError = error;
          } on FormatException {
            ultimoError = const AemetError(TipoErrorAemet.formato);
          }
        }),
      );
    }

    final avisos = <String, Aviso>{};
    for (final xml in caps.values) {
      try {
        for (final aviso in parsearCapAvisos(xml)) {
          final existente = avisos[aviso.clave];
          if (existente == null ||
              aviso.nivel.prioridad >= existente.nivel.prioridad) {
            avisos[aviso.clave] = aviso;
          }
        }
      } on FormatException {
        // Se ignora un CAP concreto roto y se conserva el resto.
      }
    }

    if (avisos.isEmpty && ultimoError != null) throw ultimoError!;
    if (avisos.isEmpty && parseado.avisos.isNotEmpty) {
      throw const AemetError(TipoErrorAemet.formato);
    }

    final estado = _EstadoAvisos(
      avisos: avisos.values.toList(),
      actualizado: parseado.actualizado ?? feed.consultado,
      totalAvisosEspana: avisos.length,
    );
    _cache.guardar('avisos', estado);
    return estado;
  }

  Future<Map<String, String>> _extraerCaps(
    List<int> datos,
    List<EntradaAviso> entradas,
  ) async {
    final bytes = Uint8List.fromList(datos);
    final List<int> tarBytes;
    if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
      tarBytes = GZipDecoder().decodeBytes(bytes);
    } else {
      tarBytes = bytes;
    }

    final archivo = TarDecoder().decodeBytes(tarBytes);
    final buscados = {
      for (final entrada in entradas) _nombreArchivo(entrada.enlace),
    };
    final resultado = <String, String>{};
    for (final file in archivo.files) {
      if (!file.isFile) continue;
      final nombre = _nombreArchivo(file.name);
      if (!buscados.contains(nombre)) continue;
      resultado[nombre] = limpiarBom(decodificarBytes(file.content));
    }
    return resultado;
  }

  List<AvisoAfectado> _coincidencias(
    List<Aviso> avisos,
    List<Favorito> favoritos,
    double radioKm,
  ) {
    final ahora = DateTime.now().toUtc();
    final resultado = <AvisoAfectado>[];
    for (final aviso in avisos) {
      if (!aviso.tieneGeometria) continue;
      final afectados = <FavoritoAfectado>[];
      for (final favorito in favoritos) {
        final punto = LatLng(favorito.latitud, favorito.longitud);
        final dentro = dentroDeAlgunPoligono(punto, aviso.poligonos);
        final distancia = dentro
            ? 0.0
            : distanciaKmAPoligonos(punto, aviso.poligonos);
        if (!dentro && distancia > radioKm) continue;
        afectados.add(
          FavoritoAfectado(
            favorito: favorito,
            dentro: dentro,
            distanciaKm: distancia,
          ),
        );
      }
      if (afectados.isEmpty) continue;
      afectados.sort((a, b) {
        if (a.dentro != b.dentro) return a.dentro ? -1 : 1;
        return a.distanciaKm.compareTo(b.distanciaKm);
      });
      resultado.add(AvisoAfectado(aviso: aviso, favoritos: afectados));
    }

    resultado.sort((a, b) {
      final aActivo = a.aviso.activoEn(ahora);
      final bActivo = b.aviso.activoEn(ahora);
      if (aActivo != bActivo) return aActivo ? -1 : 1;
      final porNivel = b.aviso.nivel.prioridad.compareTo(
        a.aviso.nivel.prioridad,
      );
      if (porNivel != 0) return porNivel;
      return a.aviso.inicio.compareTo(b.aviso.inicio);
    });
    return resultado;
  }

  String _nombreArchivo(String ruta) {
    final limpia = ruta.split('?').first;
    final partes = limpia.split('/');
    return partes.isEmpty ? limpia : partes.last;
  }
}

class _EstadoAvisos {
  const _EstadoAvisos({
    required this.avisos,
    required this.actualizado,
    required this.totalAvisosEspana,
  });

  final List<Aviso> avisos;
  final DateTime actualizado;
  final int totalAvisosEspana;
}
