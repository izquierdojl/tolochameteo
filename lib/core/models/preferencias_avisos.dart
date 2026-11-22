import 'aviso.dart';

class PreferenciasAvisos {
  const PreferenciasAvisos({
    required this.notificacionesActivas,
    required this.nivelMinimo,
    required this.radioKm,
    required this.notificarCercanos,
    required this.segundoPlano,
  });

  final bool notificacionesActivas;
  final NivelAviso nivelMinimo;
  final double radioKm;
  final bool notificarCercanos;
  final bool segundoPlano;

  factory PreferenciasAvisos.porDefecto() => const PreferenciasAvisos(
    notificacionesActivas: false,
    nivelMinimo: NivelAviso.amarillo,
    radioKm: 15,
    notificarCercanos: false,
    segundoPlano: false,
  );

  PreferenciasAvisos copyWith({
    bool? notificacionesActivas,
    NivelAviso? nivelMinimo,
    double? radioKm,
    bool? notificarCercanos,
    bool? segundoPlano,
  }) => PreferenciasAvisos(
    notificacionesActivas: notificacionesActivas ?? this.notificacionesActivas,
    nivelMinimo: nivelMinimo ?? this.nivelMinimo,
    radioKm: radioKm ?? this.radioKm,
    notificarCercanos: notificarCercanos ?? this.notificarCercanos,
    segundoPlano: segundoPlano ?? this.segundoPlano,
  );
}
