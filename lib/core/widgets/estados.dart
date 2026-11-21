import 'package:material_ui/material_ui.dart';

class EstadoCargando extends StatelessWidget {
  const EstadoCargando({super.key, this.mensaje = 'Cargando…'});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(mensaje, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accionTexto,
    this.alAccion,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final String? accionTexto;
  final VoidCallback? alAccion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 44, color: tema.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (accionTexto != null && alAccion != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: alAccion,
                child: Text(accionTexto!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EstadoError extends StatelessWidget {
  const EstadoError({super.key, required this.mensaje, this.alReintentar});

  final String mensaje;
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      color: tema.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, color: tema.colorScheme.error),
                const SizedBox(width: 8),
                Text(
                  'No se pudo completar la consulta',
                  style: tema.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: tema.colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onErrorContainer,
              ),
            ),
            if (alReintentar != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: alReintentar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ChipFuente extends StatelessWidget {
  const ChipFuente({
    super.key,
    required this.texto,
    this.icono = Icons.cloud_outlined,
  });

  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(icono, size: 16),
      label: Text(texto),
      labelStyle: Theme.of(context).textTheme.labelSmall,
    );
  }
}

class DatoLinea extends StatelessWidget {
  const DatoLinea({
    super.key,
    required this.etiqueta,
    required this.valor,
    this.icono,
    this.colorValor,
  });

  final String etiqueta;
  final String valor;
  final IconData? icono;
  final Color? colorValor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 18, color: tema.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              etiqueta,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            valor,
            style: tema.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorValor,
            ),
          ),
        ],
      ),
    );
  }
}
