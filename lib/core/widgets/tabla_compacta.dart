import 'package:material_ui/material_ui.dart';

import '../utilidades/ancho.dart';

class ColumnaCompacta {
  const ColumnaCompacta(this.etiqueta, {this.flex = 1});

  final String etiqueta;
  final int flex;
}

class DatoDetalle {
  const DatoDetalle(this.etiqueta, this.valor);

  final String etiqueta;
  final String valor;
}

class FilaTablaCompacta {
  const FilaTablaCompacta({
    required this.celdas,
    required this.resumen,
    required this.detalle,
    this.clave,
  });

  final List<Widget> celdas;
  final List<Widget> resumen;
  final List<DatoDetalle> detalle;
  final String? clave;
}

class TablaCompacta extends StatelessWidget {
  const TablaCompacta({
    super.key,
    required this.columnas,
    required this.columnasResumen,
    required this.filas,
  }) : assert(columnasResumen.length > 0);

  final List<String> columnas;
  final List<ColumnaCompacta> columnasResumen;
  final List<FilaTablaCompacta> filas;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, restricciones) {
        if (esAnchoCompacto(restricciones.maxWidth)) {
          return _vistaCompacta(context);
        }
        return _vistaCompleta(context);
      },
    );
  }

  Widget _vistaCompleta(BuildContext context) {
    final tema = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 18,
        horizontalMargin: 8,
        headingRowHeight: 36,
        dataRowMinHeight: 34,
        dataRowMaxHeight: 40,
        headingTextStyle: tema.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: tema.colorScheme.onSurfaceVariant,
        ),
        dataTextStyle: tema.textTheme.bodySmall,
        columns: [
          for (final columna in columnas) DataColumn(label: Text(columna)),
        ],
        rows: [
          for (final fila in filas)
            DataRow(cells: [for (final celda in fila.celdas) DataCell(celda)]),
        ],
      ),
    );
  }

  Widget _vistaCompacta(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      key: const ValueKey('tabla-compacta'),
      children: [
        Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: tema.colorScheme.surfaceContainerHigh,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Row(
            children: [
              for (final columna in columnasResumen)
                Expanded(
                  flex: columna.flex,
                  child: Text(
                    columna.etiqueta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(width: 24),
            ],
          ),
        ),
        for (var i = 0; i < filas.length; i++)
          _FilaCompacta(
            key: ValueKey(filas[i].clave ?? 'fila-compacta-$i'),
            fila: filas[i],
            columnas: columnasResumen,
          ),
      ],
    );
  }
}

class _FilaCompacta extends StatefulWidget {
  const _FilaCompacta({super.key, required this.fila, required this.columnas});

  final FilaTablaCompacta fila;
  final List<ColumnaCompacta> columnas;

  @override
  State<_FilaCompacta> createState() => _FilaCompactaState();
}

class _FilaCompactaState extends State<_FilaCompacta> {
  bool _abierta = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = tema.textTheme.bodySmall;
    return InkWell(
      onTap: () => setState(() => _abierta = !_abierta),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        constraints: const BoxConstraints(minHeight: 44),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: tema.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var i = 0; i < widget.columnas.length; i++)
                  Expanded(
                    flex: widget.columnas[i].flex,
                    child: DefaultTextStyle.merge(
                      style: estilo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      child: widget.fila.resumen[i],
                    ),
                  ),
                SizedBox(
                  width: 24,
                  child: Icon(
                    _abierta ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              alignment: Alignment.topLeft,
              child: _abierta
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6, right: 24),
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 2,
                        children: [
                          for (final dato in widget.fila.detalle)
                            Text(
                              '${dato.etiqueta} ${dato.valor}',
                              style: estilo?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
