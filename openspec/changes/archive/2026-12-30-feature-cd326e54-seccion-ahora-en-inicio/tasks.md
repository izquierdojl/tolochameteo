# Tasks

Cada tarea termina con `flutter analyze` y `flutter test` en verde.

## 1. Hora actual del municipio

- [x] 1.1 Comparar la previsión horaria pública de un municipio peninsular y otro canario para confirmar que AEMET usa la hora oficial local; anotar el resultado en `design.md` y, si no se cumple, corregir la decisión 2 antes de seguir
- [x] 1.2 Crear la función de hora oficial; verificar con tests de península, Canarias, invierno, verano, los dos cambios de hora y cambio de día
- [x] 1.3 Crear la selección de la hora actual; verificar con tests de coincidencia, lista vacía, hora ausente y misma hora de otro día

## 2. Municipio principal

- [x] 2.1 Guardar y leer `municipio_principal_v1` y exponer `municipioPrincipal` y `elegirPrincipal`; verificar con tests el valor por defecto, la elección, el reinicio, quitar el principal, un id no válido y que `favoritos_v1` no cambia
- [x] 2.2 Añadir la chincheta a la tarjeta de municipio, solo con dos o más; verificar con tests de widgets ambos estados, los tooltips, la pulsación y el ancho de 320 dp

## 3. Sección Ahora

- [x] 3.1 Cargar la previsión horaria del principal en `InicioController` con reloj inyectable; verificar con tests éxito, error, conservación de datos previos, cambio de principal durante la consulta, uso sin clave y ausencia de peticiones sin municipios
- [x] 3.2 Crear `SeccionAhora`; verificar con tests de widgets datos completos y parciales, carga, error, hora no publicada, tema claro y oscuro, y 320 dp
- [x] 3.3 Integrarla en Inicio entre los avisos y las tarjetas; verificar con tests su posición, que no aparece solo con estaciones, que un error no afecta a las tarjetas y que al pulsarla se abre el municipio
- [x] 3.4 Actualizarla desde el shell al volver a Inicio y al reanudar la app; verificar con tests que pasa de las 14:00 a las 15:00 en ambos casos
- [x] 3.5 Añadir la sección y el municipio principal a las capacidades de `AGENTS.md` §12; verificar con `scripts/check_openspec_config.sh` y revisando el texto

## 4. Verificación conjunta

- [x] 4.1 Ejecutar `npm run verify`; verificar que termina en verde
- [x] 4.2 Probar la app sin clave con dos municipios, uno canario; verificar los datos, el cambio de principal, el reinicio y el error sin conexión

## Workflow follow-up

- Commitear o apartar los cambios ajenos a este change (skills y configuración) antes de archivarlo.
- Archivar el change cuando se cumplan los requisitos de revisión.
