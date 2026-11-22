import 'package:latlong2/latlong.dart';
import 'package:xml/xml.dart';

import '../models/aviso.dart';

const _nsAtom = 'http://www.w3.org/2005/Atom';
const _nsCap = 'urn:oasis:names:tc:emergency:cap:1.2';

class EntradaAviso {
  const EntradaAviso({
    required this.titulo,
    required this.resumen,
    required this.enlace,
    required this.nivel,
    this.actualizado,
  });

  final String titulo;
  final String resumen;
  final String enlace;
  final NivelAviso nivel;
  final DateTime? actualizado;
}

class FeedAvisosParseado {
  const FeedAvisosParseado({
    required this.avisos,
    this.estadoCompletoUrl,
    this.actualizado,
  });

  final List<EntradaAviso> avisos;
  final String? estadoCompletoUrl;
  final DateTime? actualizado;
}

FeedAvisosParseado parsearFeedAvisos(String xml) {
  final documento = XmlDocument.parse(xml);
  final raiz = documento.rootElement;
  final entradas = _elementos(raiz, 'entry', _nsAtom);
  final avisos = <EntradaAviso>[];
  String? estadoCompletoUrl;
  DateTime? actualizado;

  final actualizadoTexto = _texto(raiz, 'updated', _nsAtom);
  if (actualizadoTexto.isNotEmpty) {
    actualizado = DateTime.tryParse(actualizadoTexto);
  }

  for (final entrada in entradas) {
    final titulo = _texto(entrada, 'title', _nsAtom);
    final resumen = _texto(entrada, 'summary', _nsAtom);
    final enlace = _enlace(entrada);
    final nivel = _nivelDesdeTexto('$titulo $resumen');

    if (enlace.endsWith('.tar.gz') ||
        titulo.toLowerCase().contains('estado completo')) {
      estadoCompletoUrl = enlace;
      continue;
    }
    if (nivel == null || enlace.isEmpty) continue;

    final fechaTexto = _texto(entrada, 'updated', _nsAtom);
    avisos.add(
      EntradaAviso(
        titulo: titulo,
        resumen: resumen,
        enlace: enlace,
        nivel: nivel,
        actualizado: DateTime.tryParse(fechaTexto),
      ),
    );
  }

  return FeedAvisosParseado(
    avisos: avisos,
    estadoCompletoUrl: estadoCompletoUrl,
    actualizado: actualizado,
  );
}

List<Aviso> parsearCapAvisos(String xml, {String? enlace}) {
  final documento = XmlDocument.parse(xml);
  final raiz = documento.rootElement;
  final infos = _elementos(raiz, 'info', _nsCap);
  if (infos.isEmpty) return const [];

  final espanoles = infos
      .where(
        (info) =>
            _texto(info, 'language', _nsCap).toLowerCase().startsWith('es'),
      )
      .toList();
  final seleccionados = espanoles.isNotEmpty ? espanoles : infos;
  final avisos = <Aviso>[];

  for (final info in seleccionados) {
    final parametros = _parametros(info);
    final nivel =
        NivelAviso.desdeTexto(parametros['nivel']) ??
        NivelAviso.desdeSeveridad(_texto(info, 'severity', _nsCap));
    if (nivel == null) continue;

    final inicio =
        _fecha(_texto(info, 'onset', _nsCap))?.toUtc() ??
        _fecha(_texto(info, 'effective', _nsCap))?.toUtc();
    final fin = _fecha(_texto(info, 'expires', _nsCap))?.toUtc();
    if (inicio == null || fin == null) continue;

    final evento = _texto(info, 'event', _nsCap);
    final fenomeno = _fenomeno(
      parametros['fenomeno'] ?? _texto(info, 'eventCode', _nsCap),
      evento,
    );
    final descripcion = _texto(info, 'description', _nsCap);
    final instruccion = _texto(info, 'instruction', _nsCap);
    final headline = _texto(info, 'headline', _nsCap);
    final web = enlace ?? _texto(info, 'web', _nsCap);
    final identificador = _textoDocumento(raiz, 'identifier');

    for (final area in _elementos(info, 'area', _nsCap)) {
      final zonaNombre = _texto(area, 'areaDesc', _nsCap);
      final zonaId = _zonaId(area);
      final poligonos = <List<LatLng>>[
        for (final poligono in _elementos(area, 'polygon', _nsCap))
          if (_parsearPoligono(poligono.innerText) case final puntos
              when puntos.length >= 3)
            puntos,
      ];

      avisos.add(
        Aviso(
          id: identificador.isEmpty
              ? '$zonaId|$fenomeno|${inicio.toIso8601String()}'
              : identificador,
          zonaId: zonaId,
          zonaNombre: zonaNombre.isEmpty ? 'Zona sin nombre' : zonaNombre,
          fenomeno: fenomeno,
          nivel: nivel,
          inicio: inicio,
          fin: fin,
          poligonos: poligonos,
          probabilidad: parametros['probabilidad'] ?? '',
          descripcion: descripcion.isNotEmpty ? descripcion : headline,
          instruccion: instruccion,
          enlace: web,
        ),
      );
    }
  }

  return avisos;
}

NivelAviso? _nivelDesdeTexto(String texto) {
  final coincidencia = RegExp(
    r'Nivel\s+(amarillo|naranja|rojo)',
    caseSensitive: false,
  ).firstMatch(texto);
  return NivelAviso.desdeTexto(coincidencia?.group(1));
}

Map<String, String> _parametros(XmlElement info) {
  final resultado = <String, String>{};
  for (final parametro in _elementos(info, 'parameter', _nsCap)) {
    final nombre = _texto(parametro, 'valueName', _nsCap).toLowerCase();
    final valor = _texto(parametro, 'value', _nsCap);
    if (nombre.contains('nivel')) resultado['nivel'] = valor;
    if (nombre.contains('fenomeno')) resultado['fenomeno'] = valor;
    if (nombre.contains('probabilidad')) resultado['probabilidad'] = valor;
  }
  return resultado;
}

String _fenomeno(String valor, String evento) {
  final partes = valor.split(';');
  final nombre = partes.length > 1 ? partes[1].trim() : '';
  if (nombre.isNotEmpty) return nombre;

  final limpio = evento
      .replaceFirst(RegExp(r'^Aviso de\s+', caseSensitive: false), '')
      .replaceFirst(RegExp(r'\s+de nivel\s+\w+$', caseSensitive: false), '')
      .trim();
  return limpio.isEmpty ? 'Meteorológico' : limpio;
}

String _zonaId(XmlElement area) {
  for (final geocodigo in _elementos(area, 'geocode', _nsCap)) {
    final nombre = _texto(geocodigo, 'valueName', _nsCap).toLowerCase();
    if (nombre.contains('zona')) {
      return _texto(geocodigo, 'value', _nsCap);
    }
  }
  final primero = _elementos(area, 'geocode', _nsCap);
  if (primero.isNotEmpty) return _texto(primero.first, 'value', _nsCap);
  return '';
}

List<LatLng> _parsearPoligono(String texto) {
  final puntos = <LatLng>[];
  for (final par in texto.trim().split(RegExp(r'\s+'))) {
    final partes = par.split(',');
    if (partes.length != 2) continue;
    final latitud = double.tryParse(partes[0].trim());
    final longitud = double.tryParse(partes[1].trim());
    if (latitud == null || longitud == null) continue;
    puntos.add(LatLng(latitud, longitud));
  }
  return puntos;
}

String _enlace(XmlElement entrada) {
  for (final enlace in _elementos(entrada, 'link', _nsAtom)) {
    final href = enlace.getAttribute('href');
    if (href != null && href.trim().isNotEmpty) return href.trim();
  }
  return '';
}

String _texto(XmlElement elemento, String nombre, String namespace) {
  final hijos = _elementos(elemento, nombre, namespace);
  return hijos.isEmpty ? '' : hijos.first.innerText.trim();
}

String _textoDocumento(XmlElement raiz, String nombre) {
  final elementos = raiz.findElements(nombre);
  if (elementos.isNotEmpty) return elementos.first.innerText.trim();
  final conNamespace = raiz.findElements(nombre, namespaceUri: _nsCap);
  return conNamespace.isEmpty ? '' : conNamespace.first.innerText.trim();
}

Iterable<XmlElement> _elementos(
  XmlElement elemento,
  String nombre, [
  String? namespace,
]) {
  final conNamespace = namespace == null
      ? elemento.findElements(nombre)
      : elemento.findElements(nombre, namespaceUri: namespace);
  if (conNamespace.isNotEmpty) return conNamespace;
  return elemento.findElements(nombre);
}

DateTime? _fecha(String texto) =>
    texto.trim().isEmpty ? null : DateTime.tryParse(texto.trim());
