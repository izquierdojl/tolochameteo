class Municipio {
  const Municipio({
    required this.id,
    required this.nombre,
    required this.provincia,
    required this.comunidad,
    required this.latitud,
    required this.longitud,
  });

  final String id;
  final String nombre;
  final String provincia;
  final String comunidad;
  final double latitud;
  final double longitud;

  String get etiqueta => '$nombre ($provincia)';

  factory Municipio.desdeJson(Map<String, dynamic> json) => Municipio(
    id: (json['id'] as String).padLeft(5, '0'),
    nombre: json['n'] as String,
    provincia: json['p'] as String,
    comunidad: json['c'] as String,
    latitud: (json['lat'] as num).toDouble(),
    longitud: (json['lon'] as num).toDouble(),
  );

  Map<String, dynamic> aJson() => {
    'id': id,
    'n': nombre,
    'p': provincia,
    'c': comunidad,
    'lat': latitud,
    'lon': longitud,
  };
}
