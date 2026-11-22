import '../models/aviso.dart';
import 'formato.dart';

class ContenidoNotificacion {
  const ContenidoNotificacion({
    required this.titulo,
    required this.cuerpo,
    required this.clave,
  });

  final String titulo;
  final String cuerpo;
  final String clave;
}

ContenidoNotificacion construirContenidoNotificacion(AvisoAfectado aviso) {
  final afectados = aviso.dentro.isNotEmpty ? aviso.dentro : aviso.cerca;
  final nombres = afectados.map((f) => f.favorito.nombre).toList();
  final resumen = _resumenNombres(nombres);
  final cuerpo = [
    aviso.aviso.zonaNombre,
    if (resumen.isNotEmpty) resumen,
    'hasta ${formatearHoraConDia(aviso.aviso.fin)}',
  ].join(' · ');

  return ContenidoNotificacion(
    titulo:
        'Aviso ${aviso.aviso.nivel.etiqueta.toLowerCase()} por '
        '${aviso.aviso.fenomeno.toLowerCase()}',
    cuerpo: cuerpo,
    clave: aviso.aviso.clave,
  );
}

String _resumenNombres(List<String> nombres) {
  if (nombres.isEmpty) return '';
  if (nombres.length == 1) return nombres.first;
  if (nombres.length == 2) return '${nombres[0]} y ${nombres[1]}';
  return '${nombres[0]}, ${nombres[1]} y ${nombres.length - 2} más';
}
