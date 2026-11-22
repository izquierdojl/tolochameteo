# Design

## Context

El README actual tiene 197 líneas y mezcla presentación del producto con infraestructura,
builds y OpenSpec. No hay carpeta `docs/` ni `LICENSE`. El paquete RPM declara
`License: Proprietary` y la pantalla «Acerca de» solo muestra las licencias de los
paquetes de Flutter. Las capturas no existen.

Este change se aplica después de los tres changes de UI para que las imágenes muestren
el resultado final. Ver `proposal.md` para la motivación.

## Goals / Non-Goals

**Goals:**

- Que el README se entienda sin conocimientos técnicos y muestre la app con capturas.
- Que la información técnica siga disponible, ordenada y enlazada desde `docs/`.
- Que el repositorio declare MIT de forma coherente (LICENSE, README, RPM, Acerca de).
- Que las capturas sean reales, reproducibles y no expongan secretos.

**Non-Goals:**

- Cambiar el comportamiento de la app.
- Crear una web de producto o una tienda de aplicaciones.
- Reorganizar `deploy/` o `packaging/`; solo se enlazan.
- Traducir la documentación.

## Decisions

### README de producto y `docs/` técnica

El README se queda con lo que necesita alguien que quiere usar la app:

1. Cabecera con nombre, frase corta, badges (CI, release, Docker, licencia MIT) y una
   captura principal.
2. «Qué puedes hacer» con las funciones clave y una tabla de capturas.
3. Descarga e instalación por plataforma, con enlaces a la última release.
4. Clave de AEMET: previsión sin clave, estaciones con clave gratuita y dónde ponerla.
5. Privacidad y atribución en dos bloques breves.
6. Licencia MIT y nota sobre los datos de AEMET, OpenStreetMap y RainViewer.
7. «Documentación técnica» con enlaces a `docs/`.

Los detalles actuales de «Servidor central», «Desarrollo», «Estructura», «OpenSpec» y
«CI/CD» se mueven a `docs/`, no se duplican. `deploy/VPS.md` y `packaging/README.md` se
enlazan desde los documentos correspondientes.

### Índice técnico

```text
docs/README.md             índice y mapa de documentos
docs/arquitectura.md       stack, capas, estructura y decisiones
docs/desarrollo.md         entorno, comandos, tests y builds
docs/openspec.md           changes, ramas, versiones y releases
docs/ci-cd.md              workflows, artefactos y publicación
docs/servidor-central.md   proxy, Docker, VPS y Apache
docs/datos.md              AEMET, catálogos, mapas y atribuciones
docs/capturas/             capturas para el README
```

Cada documento empieza con un párrafo de propósito y enlaces de vuelta al índice y al
README. Se evita repetir la constitución de `AGENTS.md`; se enlaza.

### Licencia MIT coherente

- `LICENSE` con el texto MIT estándar, `Copyright (c) 2026 Izquierdo JL`.
- README con badge y sección «Licencia»; se aclara que MIT cubre el código y que los datos
  de AEMET, OpenStreetMap y RainViewer mantienen sus condiciones y atribuciones.
- `packaging/linux/tolochameteo.spec`: `License: MIT`.
- «Acerca de»: nueva entrada «Licencia MIT» que abre el archivo del repositorio.
- Se mantiene `showLicensePage` para las licencias de los paquetes.

**Alternativa descartada:** cambiar también el copyright de todos los archivos o añadir
cabeceras SPDX. Es ruido innecesario para este repositorio y no aporta al usuario.

### Capturas con datos de ejemplo

Se usa el emulador Android `Medium_Phone_API_37.0`:

- Favoritos de ejemplo: Calanda como municipio y su estación, más un par de municipios
  para que Inicio no parezca vacío.
- Tema claro para las capturas principales; una captura oscura opcional.
- Barra de estado limpia con el modo demo de Android (hora fija, batería llena, sin
  notificaciones) o recorte posterior.
- Capturas: Inicio, Previsión 7 días, Previsión 48 horas, Detalle de estación y Mapa.
- `adb exec-out screencap -p` y reducción a unos 540 px de ancho para el README.
- Nunca se captura la pantalla de Ajustes con la clave o el token; si aparece un aviso
  con datos locales, se evita o se recorta.

**Alternativa descartada:** capturas generadas con fixtures en tests. Son deterministas,
pero no representan la app real ni el render del dispositivo; para el README compensa
más el emulador. Si en el futuro se automatiza, se puede añadir un script sin cambiar el
README.

### Verificación de enlaces y formato

No se añade una dependencia de Markdown. Se verifica con:

- `npm run verify` (OpenSpec, formato, analyze y tests).
- Un recorrido manual de los enlaces relativos del README y de `docs/README.md`.
- `grep` para comprobar que no quedan enlaces a secciones movidas y que el RPM dice MIT.
- Revisión visual de las capturas y de su tamaño.

## Risks / Trade-offs

- **Capturas desactualizadas si la UI cambia después** → se toman al final del último
  change de UI y se revisan antes de archivar.
- **PNG grandes en el repositorio** → reducción y optimización; se apunta a menos de
  300 KB por captura.
- **Duplicación entre README y docs** → se mueve el contenido, no se copia; los enlaces
  apuntan a una sola fuente.
- **La licencia MIT puede interpretarse como si cubriera los datos** → se añade una nota
  explícita sobre AEMET, OpenStreetMap y RainViewer.
- **El titular de la licencia debe ser el correcto** → se confirma con el usuario antes
  de escribir `LICENSE`; por defecto `Izquierdo JL`.

## Migration Plan

- Sin migración de datos ni cambios de comportamiento.
- Rollback: revertir el change; la app sigue igual.
- Verificación final con `npm run verify` y lectura completa del README renderizado.
