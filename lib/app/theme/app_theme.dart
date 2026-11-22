import 'package:material_ui/material_ui.dart';

import '../../core/models/aviso.dart';

abstract final class Paleta {
  static const pine950 = Color(0xFF08100B);
  static const pine900 = Color(0xFF0F1A12);
  static const pine800 = Color(0xFF17291C);
  static const pine700 = Color(0xFF203A28);
  static const pine600 = Color(0xFF2C4F38);
  static const pine500 = Color(0xFF3C6A4D);
  static const pine400 = Color(0xFF5F8F73);
  static const pine300 = Color(0xFF8CB29A);
  static const pine200 = Color(0xFFBCD2C4);
  static const pine100 = Color(0xFFDEEAE2);
  static const pine50 = Color(0xFFF0F5F1);
  static const ochre600 = Color(0xFFA67430);
  static const ochre500 = Color(0xFFC0883E);
  static const ochre400 = Color(0xFFD3A568);
  static const ochre300 = Color(0xFFE2C091);
  static const moss500 = Color(0xFF9AAE63);
  static const moss400 = Color(0xFFB4C47E);
  static const sky300 = Color(0xFF8FC3DE);
  static const sky500 = Color(0xFF5D9FC4);
  static const sky700 = Color(0xFF356D8C);
}

@immutable
class ColoresMeteo extends ThemeExtension<ColoresMeteo> {
  const ColoresMeteo({
    required this.tempMax,
    required this.tempMin,
    required this.precipitacion,
    required this.viento,
    required this.aviso,
    required this.radar,
    required this.avisoAmarillo,
    required this.avisoNaranja,
    required this.avisoRojo,
  });

  final Color tempMax;
  final Color tempMin;
  final Color precipitacion;
  final Color viento;
  final Color aviso;
  final Color radar;
  final Color avisoAmarillo;
  final Color avisoNaranja;
  final Color avisoRojo;

  Color colorAviso(NivelAviso nivel) => switch (nivel) {
    NivelAviso.amarillo => avisoAmarillo,
    NivelAviso.naranja => avisoNaranja,
    NivelAviso.rojo => avisoRojo,
  };

  @override
  ColoresMeteo copyWith({
    Color? tempMax,
    Color? tempMin,
    Color? precipitacion,
    Color? viento,
    Color? aviso,
    Color? radar,
    Color? avisoAmarillo,
    Color? avisoNaranja,
    Color? avisoRojo,
  }) => ColoresMeteo(
    tempMax: tempMax ?? this.tempMax,
    tempMin: tempMin ?? this.tempMin,
    precipitacion: precipitacion ?? this.precipitacion,
    viento: viento ?? this.viento,
    aviso: aviso ?? this.aviso,
    radar: radar ?? this.radar,
    avisoAmarillo: avisoAmarillo ?? this.avisoAmarillo,
    avisoNaranja: avisoNaranja ?? this.avisoNaranja,
    avisoRojo: avisoRojo ?? this.avisoRojo,
  );

  @override
  ColoresMeteo lerp(ThemeExtension<ColoresMeteo>? other, double t) {
    if (other is! ColoresMeteo) return this;
    return ColoresMeteo(
      tempMax: Color.lerp(tempMax, other.tempMax, t)!,
      tempMin: Color.lerp(tempMin, other.tempMin, t)!,
      precipitacion: Color.lerp(precipitacion, other.precipitacion, t)!,
      viento: Color.lerp(viento, other.viento, t)!,
      aviso: Color.lerp(aviso, other.aviso, t)!,
      radar: Color.lerp(radar, other.radar, t)!,
      avisoAmarillo: Color.lerp(avisoAmarillo, other.avisoAmarillo, t)!,
      avisoNaranja: Color.lerp(avisoNaranja, other.avisoNaranja, t)!,
      avisoRojo: Color.lerp(avisoRojo, other.avisoRojo, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData get oscuro => _construir(Brightness.dark);
  static ThemeData get claro => _construir(Brightness.light);

  static ThemeData _construir(Brightness brillo) {
    final oscuro = brillo == Brightness.dark;
    final esquema = ColorScheme.fromSeed(
      seedColor: Paleta.ochre500,
      brightness: brillo,
    );
    final superficie = oscuro ? Paleta.pine950 : Paleta.pine50;
    final texto = oscuro ? Paleta.pine100 : Paleta.pine900;
    final colores = esquema.copyWith(
      surface: superficie,
      onSurface: texto,
      surfaceContainer: oscuro ? Paleta.pine900 : Colors.white,
      surfaceContainerHigh: oscuro ? Paleta.pine800 : Paleta.pine100,
      tertiary: oscuro ? Paleta.pine300 : Paleta.pine600,
      outlineVariant: oscuro ? Paleta.pine700 : Paleta.pine200,
    );
    return ThemeData(
      colorScheme: colores,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: superficie,
      appBarTheme: AppBarTheme(
        backgroundColor: superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colores.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colores.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: colores.surfaceContainer,
        indicatorColor: colores.secondaryContainer,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colores.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colores.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colores.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colores.surfaceContainerHigh,
        side: BorderSide(color: colores.outlineVariant.withValues(alpha: 0.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(
        color: colores.outlineVariant.withValues(alpha: 0.5),
      ),
      extensions: [
        ColoresMeteo(
          tempMax: oscuro ? Paleta.ochre400 : Paleta.ochre600,
          tempMin: oscuro ? Paleta.sky300 : Paleta.sky700,
          precipitacion: oscuro ? Paleta.sky300 : Paleta.sky500,
          viento: oscuro ? Paleta.pine300 : Paleta.pine500,
          aviso: oscuro ? Paleta.ochre400 : Paleta.ochre600,
          radar: oscuro ? Paleta.moss400 : Paleta.moss500,
          avisoAmarillo: oscuro
              ? const Color(0xFFF4E72A)
              : const Color(0xFF9A7400),
          avisoNaranja: oscuro
              ? const Color(0xFFF6BA2C)
              : const Color(0xFFC45D00),
          avisoRojo: oscuro ? const Color(0xFFFF7A7A) : const Color(0xFFC62828),
        ),
      ],
    );
  }
}

extension ColoresMeteoContexto on BuildContext {
  ColoresMeteo get coloresMeteo => Theme.of(this).extension<ColoresMeteo>()!;
}
