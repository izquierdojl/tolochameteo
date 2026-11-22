import '../../../core/models/aviso.dart';
import '../../../core/models/favorito.dart';
import '../../../core/utilidades/formato.dart';

String resumenFavoritosAfectados(AvisoAfectado aviso) {
  final dentro = aviso.dentro.map((f) => f.favorito.nombre).toList();
  if (dentro.isNotEmpty) {
    return 'Afecta a ${_unirNombres(dentro)}';
  }

  final cerca = aviso.cerca.map((f) => f.favorito.nombre).toList();
  if (cerca.isEmpty) return '';
  final distancia = formatearDistancia(aviso.distanciaMinima);
  return 'Cerca de ${_unirNombres(cerca)} ($distancia)';
}

String detalleFavoritoAfectado(FavoritoAfectado afectado) {
  final tipo = afectado.favorito.tipo == TipoFavorito.municipio
      ? 'municipio'
      : 'estación';
  final situacion = afectado.dentro
      ? 'dentro de la zona'
      : 'a ${formatearDistancia(afectado.distanciaKm)}';
  return '${afectado.favorito.nombre} ($tipo) · $situacion';
}

String _unirNombres(List<String> nombres) {
  if (nombres.isEmpty) return '';
  if (nombres.length == 1) return nombres.first;
  if (nombres.length == 2) return '${nombres[0]} y ${nombres[1]}';
  return '${nombres[0]}, ${nombres[1]} y ${nombres.length - 2} más';
}
