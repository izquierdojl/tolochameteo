import 'package:geolocator/geolocator.dart';

class PosicionUsuario {
  const PosicionUsuario({required this.latitud, required this.longitud});
  final double latitud;
  final double longitud;
}

class ResultadoUbicacion {
  const ResultadoUbicacion({this.posicion, this.mensaje});
  final PosicionUsuario? posicion;
  final String? mensaje;
  bool get correcto => posicion != null;
}

class ServicioUbicacion {
  Future<ResultadoUbicacion> obtener() async {
    try {
      final habilitada = await Geolocator.isLocationServiceEnabled();
      if (!habilitada) {
        return const ResultadoUbicacion(
          mensaje: 'Activa la ubicación del sistema para buscar cerca de ti.',
        );
      }
      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied) {
        return const ResultadoUbicacion(
          mensaje: 'Sin permiso de ubicación no se puede ordenar por cercanía.',
        );
      }
      if (permiso == LocationPermission.deniedForever) {
        return const ResultadoUbicacion(
          mensaje: 'El permiso de ubicación está bloqueado. Actívalo en los ajustes del sistema.',
        );
      }
      final posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return ResultadoUbicacion(
        posicion: PosicionUsuario(
          latitud: posicion.latitude,
          longitud: posicion.longitude,
        ),
      );
    } on Exception {
      return const ResultadoUbicacion(
        mensaje: 'La ubicación no está disponible en esta plataforma o no se pudo obtener.',
      );
    }
  }
}
