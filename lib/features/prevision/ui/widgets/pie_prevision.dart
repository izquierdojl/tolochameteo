import 'package:material_ui/material_ui.dart';

import '../../../../core/models/prevision.dart';
import '../../../../core/utilidades/formato.dart';

class PiePrevision extends StatelessWidget {
  const PiePrevision({super.key, this.fuente, this.elaborado});

  final FuentePrevision? fuente;
  final DateTime? elaborado;

  @override
  Widget build(BuildContext context) {
    final partes = <String>[
      if (fuente != null)
        fuente == FuentePrevision.opendata
            ? 'AEMET OpenData'
            : 'AEMET XML público',
      if (elaborado != null) formatearActualizado(elaborado),
    ];
    if (partes.isEmpty) return const SizedBox.shrink();

    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        partes.join(' · '),
        textAlign: TextAlign.center,
        style: tema.textTheme.labelSmall?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
