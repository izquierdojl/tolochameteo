class Estacion {
  const Estacion({
    required this.id,
    required this.nombre,
    required this.provincia,
    required this.comunidad,
    required this.latitud,
    required this.longitud,
    required this.altitud,
  });

  final String id;
  final String nombre;
  final String provincia;
  final String comunidad;
  final double latitud;
  final double longitud;
  final int altitud;

  String get etiqueta => '$nombre ($provincia)';

  factory Estacion.desdeJson(Map<String, dynamic> json) => Estacion(
    id: json['id'] as String,
    nombre: json['n'] as String,
    provincia: json['p'] as String,
    comunidad: json['c'] as String,
    latitud: (json['lat'] as num).toDouble(),
    longitud: (json['lon'] as num).toDouble(),
    altitud: (json['alt'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> aJson() => {
    'id': id,
    'n': nombre,
    'p': provincia,
    'c': comunidad,
    'lat': latitud,
    'lon': longitud,
    'alt': altitud,
  };
}
