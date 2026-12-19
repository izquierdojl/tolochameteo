# Design

## Context

Las tres tablas son casi idénticas: tarjeta con cabecera, `SingleChildScrollView`
horizontal y `DataTable` con los mismos estilos (`columnSpacing: 18`, alturas de fila,
`labelSmall`). Solo cambian las columnas y los avisos. Ver proposal.md para la
motivación.

## Goals / Non-Goals

**Goals:**
- Un componente compartido que reciba definiciones de columna (completa/clave) y un
  constructor de detalle, y elija la vista por ancho.
- No repetir estilos de tabla en tres archivos.

**Non-Goals:**
- Cambiar modelos, controladores, orden de filas o textos de aviso.
- Añadir gráficos o ordenación interactiva.

## Decisions

1. **Componente `TablaCompacta` en `lib/core/widgets/`.** Recibe filas con celdas clave,
   celdas de detalle y las columnas completas para la vista ancha. En ancho ≥ 600 dp
   renderiza el `DataTable` existente con los estilos centralizados; en estrecho, una
   lista de filas con `InkWell` y `AnimatedSize`. Alternativa: `ExpansionTile` por fila;
   descartada porque añade paddings y flechas que quitan espacio.
2. **Umbral compartido.** La constante del umbral compacto (600 dp) vive en `lib/core` y la
   usan este change y el de previsión horaria; el que se implemente primero la crea.
3. **Columnas clave.** Observación: hora, temperatura, precipitación y viento con racha.
   Diarias: día, mínima, máxima y precipitación. El resto va al detalle, con etiqueta y
   unidad.
4. **Claves de test.** La vista ancha conserva las claves actuales (`tabla-resumen-*`,
   `tabla-climatologia-*`); la compacta añade claves por fila.
5. **Cabeceras.** Se mantienen título, periodo y avisos; se compactan márgenes y se evita
   repetir texto, sin quitar el aviso de provisionalidad ni el de retraso, que son
   obligatorios por AGENTS.md.

## Risks / Trade-offs

- [Un componente genérico mal diseñado complica casos simples] → Mantenerlo mínimo: dos
  vistas, lista de columnas y constructor de detalle.
- [Dos implementaciones de tabla pueden divergir] → Ambas leen las mismas filas y
  formateadores, y los tests cubren las dos vistas con los mismos datos.
- [Los tests existentes asumen un `DataTable`] → Se ejecutan a ancho ≥ 600 dp y no
  cambian; los nuevos fijan el tamaño con `tester.view`.
