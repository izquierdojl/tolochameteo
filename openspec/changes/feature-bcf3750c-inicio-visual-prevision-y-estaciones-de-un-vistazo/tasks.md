# Tasks

## 1. Base visual compartida

- [x] 1.1 Añadir `SituacionCielo` y `situacionDesdeEstado` en
  `lib/core/utilidades/iconos_meteo.dart`, corrigiendo el orden de `poco nuboso`, y
  verificar con tests unitarios de las descripciones reales de AEMET (despejado, poco
  nuboso, nuboso, cubierto, lluvia, chubascos, nieve, tormenta, niebla y noche).
- [x] 1.2 Añadir `gradosDesdeRumbo(String)` para convertir `N`, `NE`, `SO`, `C`, etc.
  a grados, con tests de los 16 rumbos, calma y valores vacíos.
- [x] 1.3 Crear `EscenaCielo` en `lib/core/widgets/` con composición de sol, nube,
  lluvia, nieve, tormenta, niebla y noche usando solo iconos y colores del tema;
  verificar con widget tests de cada situación y del tamaño solicitado.
- [x] 1.4 Crear `FlechaViento` en `lib/core/widgets/` con flecha girada, dirección
  textual y velocidad; verificar con tests de 0°, 90°, 180°, calma y texto accesible.

## 2. Tarjetas de Inicio

- [x] 2.1 Extraer y rediseñar `TarjetaMunicipioInicio` en
  `lib/features/inicio/ui/widgets/` con temperatura máxima/mínima grande, escena,
  precipitación, viento y descripción con `maxLines`; verificar con widget tests de
  previsión completa, viento ausente y descripción larga a 320 dp.
- [x] 2.2 Extraer y rediseñar `TarjetaEstacionInicio` en
  `lib/features/inicio/ui/widgets/` con termómetro, sensación, humedad, viento, racha,
  hora y precipitación/nieve medidas, sin escena del cielo; verificar con widget tests
  de observación completa, sin viento, con lluvia/nieve y sin clave.
- [x] 2.3 Integrar ambas tarjetas en `InicioPantalla` con rejilla de una columna por
  debajo de 700 dp y dos columnas a partir de ahí, conservando los estados de carga,
  error, sin clave y vacío; verificar con widget tests de 320 dp y 900 dp y comprobar
  que no hay desbordamientos.

## 3. Verificación

- [x] 3.1 Ejecutar `dart format .`, `flutter analyze` y `flutter test` y comprobar que
  todo queda en verde.
- [x] 3.2 Probar en el emulador Android y en Linux con tema claro y oscuro que las
  tarjetas se leen, la flecha apunta correctamente y no hay overflow a 320 dp.

## Workflow follow-up

- Archivar el change después de la revisión y del commit en `dev`.
- Crear el change `prevision-visual` al archivar este, para reutilizar `EscenaCielo` y
  `FlechaViento`.
