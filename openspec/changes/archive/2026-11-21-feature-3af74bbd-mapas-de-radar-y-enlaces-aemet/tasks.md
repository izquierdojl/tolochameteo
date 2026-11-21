# Tasks

## 1. Servicios

- [x] 1.1 Cliente RainViewer con manifiesto y fotogramas
- [x] 1.2 Cliente AEMET de timeline, imagen y bounds del radar
- [x] 1.3 Controlador con fuentes, índice, reproducción y caché
- [x] 1.4 Resolución de URLs absolutas/relativas para web y Docker

## 2. UI

- [x] 2.1 Mapa OpenStreetMap con atribución y zoom inicial
- [x] 2.2 Capa RainViewer animada y control de opacidad
- [x] 2.3 Capa AEMET con `OverlayImageLayer` y bounds
- [x] 2.4 Controles de fuente, play/pausa, slider, hora y visibilidad
- [x] 2.5 Enlaces a mapas oficiales de AEMET y ubicación del usuario
- [x] 2.6 Aviso de conexión y estados de error/vacío

## 3. Docker

- [x] 3.1 Proxy nginx de solo lectura para AEMET sin registrar la clave
- [x] 3.2 Build args de Flutter para usar `/aemet-api`, `/aemet-xml` y `/aemet-eltiempo`
- [x] 3.3 Imagen construida y endpoints probados (XML, timeline e imagen)

## 4. Verificación

- [x] 4.1 `flutter analyze` y `flutter test` en verde
- [x] 4.2 Build web y APK/Linux correctos
- [x] 4.3 Build web y proxy de AEMET probados sobre la imagen Docker (XML, timeline e imagen PNG)
