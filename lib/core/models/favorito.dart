import 'estacion.dart';
import 'municipio.dart';

enum TipoFavorito { municipio, estacion }

class Favorito {
  const Favorito({
    required this.tipo,
    required this.id,
    required this.nombre,
    required this.provincia,
    required this.comunidad,
    required this.latitud,
    required this.longitud,
    this.altitud,
  });

  final TipoFavorito tipo;
  final String id;
  final String nombre;
  final String provincia;
  final String comunidad;
  final double latitud;
  final double longitud;
  final int? altitud;

  String get clave => '${tipo.name}:$id';
  String get etiqueta => '$nombre ($provincia)';

  factory Favorito.desdeMunicipio(Municipio municipio) => Favorito(
    tipo: TipoFavorito.municipio,
    id: municipio.id,
    nombre: municipio.nombre,
    provincia: municipio.provincia,
    comunidad: municipio.comunidad,
    latitud: municipio.latitud,
    longitud: municipio.longitud,
  );

  factory Favorito.desdeEstacion(Estacion estacion) => Favorito(
    tipo: TipoFavorito.estacion,
    id: estacion.id,
    nombre: estacion.nombre,
    provincia: estacion.provincia,
    comunidad: estacion.comunidad,
    latitud: estacion.latitud,
    longitud: estacion.longitud,
    altitud: estacion.altitud,
  );

  Municipio aMunicipio() => Municipio(
    id: id,
    nombre: nombre,
    provincia: provincia,
    comunidad: comunidad,
    latitud: latitud,
    longitud: longitud,
  );

  Estacion aEstacion() => Estacion(
    id: id,
    nombre: nombre,
    provincia: provincia,
    comunidad: comunidad,
    latitud: latitud,
    longitud: longitud,
    altitud: altitud ?? 0,
  );

  factory Favorito.desdeJson(Map<String, dynamic> json) => Favorito(
    tipo: TipoFavorito.values.firstWhere(
      (tipo) => tipo.name == json['tipo'],
      orElse: () => TipoFavorito.municipio,
    ),
    id: json['id'] as String,
    nombre: json['nombre'] as String,
    provincia: json['provincia'] as String,
    comunidad: json['comunidad'] as String? ?? '',
    latitud: (json['lat'] as num).toDouble(),
    longitud: (json['lon'] as num).toDouble(),
    altitud: (json['alt'] as num?)?.toInt(),
  );

  Map<String, dynamic> aJson() => {
    'tipo': tipo.name,
    'id': id,
    'nombre': nombre,
    'provincia': provincia,
    'comunidad': comunidad,
    'lat': latitud,
    'lon': longitud,
    if (altitud != null) 'alt': altitud,
  };
}
