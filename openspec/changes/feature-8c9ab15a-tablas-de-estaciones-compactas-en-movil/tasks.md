# Tasks

## 1. Componente compartido

- [ ] 1.1 Crear `TablaCompacta` con vista ancha (`DataTable` con estilos centralizados) y vista compacta (filas con detalle desplegable) y verificar con widget tests de ambos anchos y de plegado
- [ ] 1.2 Reutilizar o crear la constante del umbral de ancho compacto (600 dp) en `lib/core` y verificar que `flutter analyze` pasa

## 2. Migrar las tablas

- [ ] 2.1 Migrar `TablaObservacionesEstacion` al componente (hora, temperatura, precipitación y viento con racha; detalle con sensación y humedad) y verificar `test/tabla_observaciones_estacion_test.dart` a 800 dp y a 320 dp sin desbordes
- [ ] 2.2 Migrar `TablaResumenReciente` (día, mínima, máxima y precipitación; detalle con media, viento y racha) manteniendo la etiqueta «Provisional» y el aviso, y verificar `test/tabla_resumen_reciente_test.dart` en ambos anchos
- [ ] 2.3 Migrar `TablaClimatologia` con el mismo esquema manteniendo el aviso de retraso y verificar `test/tabla_climatologia_test.dart` en ambos anchos
- [ ] 2.4 Compactar las cabeceras sin quitar avisos y verificar con test que el orden más reciente primero y el periodo cubierto no cambian

## 3. Cierre

- [ ] 3.1 Actualizar `openspec/specs` al archivar y comprobar `bash scripts/check_changes.sh`
- [ ] 3.2 Ejecutar `npm run verify` en verde y probar manualmente en emulador a 360 dp y en escritorio, junto con el change de previsión horaria
