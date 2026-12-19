# Design

## Context

`TablaHoras` pinta una tabla fija de 666 dp (11 columnas) dentro de un
`SingleChildScrollView` horizontal. Los datos llegan como `List<HoraPrevision>` y el
agrupado por día ya existe en el propio widget. Ver proposal.md para la motivación. La
vista diaria ya usa un patrón de detalle desplegable (`TarjetaDia`, `periodos_dia.dart`).
El gráfico horario queda fuera de este change.

## Goals / Non-Goals

**Goals:**
- Sin scroll horizontal por debajo de 600 dp, con la información clave de cada hora a la
  vista.
- Mantener la tabla completa y sus claves de test en anchos grandes.
- Agrupar y resumir en funciones puras, sin lógica de negocio en los widgets.

**Non-Goals:**
- Cambiar el gráfico, los modelos, los parsers o las fuentes de datos.
- Preferencias de usuario para elegir la vista (se decide solo por ancho).

## Decisions

1. **Umbral por ancho disponible, no por plataforma.** `LayoutBuilder` dentro de la
   tarjeta con umbral 600 dp (constante compartida con el change de estaciones). Un
   escritorio con ventana estrecha obtiene también la vista compacta. Alternativa:
   `MediaQuery` por plataforma, descartada porque falla con ventanas redimensionables y
   paneles divididos.
2. **Franjas de seis horas.** Se reutiliza la idea de periodos de `periodos_dia.dart` pero
   con cuatro franjas (00-06, 06-12, 12-18, 18-24), porque la previsión horaria permite
   resumir con datos reales. Una función pura `agruparEnFranjas(List<HoraPrevision>)`
   devuelve franjas con sus horas y un resumen (cielo representativo, mín/máx,
   precipitación acumulada, racha máxima). Alternativa: tarjetas de dos líneas por hora
   sin agrupar; descartada por alargar las 48 filas.
3. **Cielo representativo de la franja.** Se toma el de la hora central disponible; es una
   simplificación explícita y el detalle por hora sigue mostrando el real.
4. **Detalle por toque con `AnimatedSize`/`ExpansionTile` ligeros**, sin dependencias
   nuevas. Estado de plegado local al widget (es estado de UI, no de negocio).
5. **Tabla completa sin cambios** en ≥ 600 dp, incluidas las claves `fila-hora-*` y
   `banda-dia-*`, para no romper los tests existentes. La vista compacta usa claves
   propias (`franja-*`, `hora-compacta-*`).
6. **Cabecera.** La nota pasa a un `IconButton` de información con `Tooltip`/diálogo
   corto en compacto; en ancho se mantiene el texto.

## Risks / Trade-offs

- [Se pierde la comparación visual en columnas entre horas] → El gráfico superior cubre la
  tendencia y la tabla completa sigue en pantallas anchas.
- [Resumen de franja engañoso por ausencia de datos] → Los campos sin valor muestran
  guion y las franjas parciales calculan solo con sus horas.
- [Toques extra para ver el detalle] → La franja inicial va desplegada y las horas
  muestran ya los campos más usados.
- [Tests con ancho de pantalla por defecto de 800 dp] → Los tests existentes siguen en
  vista completa; los nuevos fijan el tamaño con `tester.view`.
