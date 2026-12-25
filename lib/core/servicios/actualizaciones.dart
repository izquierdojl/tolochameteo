import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/version_release.dart';

enum ModoActualizacion { instalar, enlazar, ninguno }

ModoActualizacion modoActualizacion({
  required bool web,
  required TargetPlatform plataforma,
}) {
  if (web) return ModoActualizacion.ninguno;
  return switch (plataforma) {
    TargetPlatform.android => ModoActualizacion.instalar,
    TargetPlatform.linux || TargetPlatform.windows => ModoActualizacion.enlazar,
    _ => ModoActualizacion.ninguno,
  };
}

enum FalloConsulta {
  red('No se pudo consultar GitHub. Revisa tu conexión e inténtalo de nuevo.'),
  limite('GitHub ha limitado las consultas desde tu red. Inténtalo más tarde.'),
  respuesta('GitHub no ha devuelto una versión válida. Inténtalo más tarde.');

  const FalloConsulta(this.mensaje);

  final String mensaje;
}

class ErrorConsultaActualizacion implements Exception {
  const ErrorConsultaActualizacion(this.fallo);

  final FalloConsulta fallo;
}

abstract interface class ServicioActualizaciones {
  Future<VersionRelease> ultimaRelease();
}

class ServicioActualizacionesGitHub implements ServicioActualizaciones {
  ServicioActualizacionesGitHub({
    http.Client Function() crearCliente = http.Client.new,
    this.tiempoMaximo = const Duration(seconds: 15),
  }) : _crearCliente = crearCliente;

  static final _url = Uri.https(
    'api.github.com',
    '/repos/izquierdojl/tolochameteo/releases/latest',
  );

  final http.Client Function() _crearCliente;
  final Duration tiempoMaximo;

  @override
  Future<VersionRelease> ultimaRelease() async {
    final cliente = _crearCliente();
    try {
      final respuesta = await cliente
          .get(_url, headers: const {'accept': 'application/vnd.github+json'})
          .timeout(tiempoMaximo);
      if (respuesta.statusCode == 403 || respuesta.statusCode == 429) {
        throw const ErrorConsultaActualizacion(FalloConsulta.limite);
      }
      if (respuesta.statusCode != 200) {
        throw const ErrorConsultaActualizacion(FalloConsulta.respuesta);
      }
      final release = VersionRelease.desdeJson(
        jsonDecode(utf8.decode(respuesta.bodyBytes)),
      );
      if (release == null) {
        throw const ErrorConsultaActualizacion(FalloConsulta.respuesta);
      }
      return release;
    } on ErrorConsultaActualizacion {
      rethrow;
    } on FormatException {
      throw const ErrorConsultaActualizacion(FalloConsulta.respuesta);
    } on Exception {
      throw const ErrorConsultaActualizacion(FalloConsulta.red);
    } finally {
      cliente.close();
    }
  }
}
