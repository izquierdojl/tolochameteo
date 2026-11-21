# Tasks

## 1. Cliente y modelos

- [x] 1.1 `AemetCliente` con sobre de dos pasos, errores y decodificación tolerante
- [x] 1.2 `AemetXmlCliente` para la previsión pública sin clave
- [x] 1.3 Modelos `DiaPrevision`, `HoraPrevision` y `PrevisionMunicipio`
- [x] 1.4 Parsers JSON diario/horario y XML diario/horario
- [x] 1.5 Tests con fixtures reales de AEMET

## 2. Repositorio

- [x] 2.1 Selección de fuente OpenData/XML y fallback
- [x] 2.2 Caché de 10 minutos y limpieza manual
- [x] 2.3 Errores tipados y mensajes en español

## 3. UI

- [x] 3.1 Selector de municipio favorito y cabecera con resumen de hoy
- [x] 3.2 Pestaña 7 días con tarjetas y detalle por periodos
- [x] 3.3 Pestaña 48 horas con gráfico y tabla completa
- [x] 3.4 Estados de carga, error, sin datos y fuente usada
- [x] 3.5 Pull-to-refresh y favorito desde la cabecera

## 4. Verificación

- [x] 4.1 `flutter analyze` y `flutter test` en verde
- [x] 4.2 Build APK/Linux/web correcto
- [x] 4.3 Prueba manual con XML público y con clave (cuando esté disponible)
