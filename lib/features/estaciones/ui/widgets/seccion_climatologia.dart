import 'package:material_ui/material_ui.dart';

import '../../../../core/models/observacion.dart';
import '../../../../core/models/resumen_diario.dart';
import 'tabla_climatologia.dart';
import 'tabla_resumen_reciente.dart';

class SeccionClimatologia extends StatelessWidget {
  const SeccionClimatologia({
    super.key,
    required this.diasValidados,
    required this.diasRecientes,
    this.elaboradoReciente,
    this.hoy,
  });

  final List<ObservacionDiaria> diasValidados;
  final List<ResumenDiarioDia> diasRecientes;
  final DateTime? elaboradoReciente;
  final DateTime? hoy;

  @override
  Widget build(BuildContext context) {
    if (diasValidados.isEmpty && diasRecientes.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (diasRecientes.isNotEmpty) ...[
          TablaResumenReciente(
            dias: diasRecientes,
            elaborado: elaboradoReciente,
          ),
          if (diasValidados.isNotEmpty) const SizedBox(height: 12),
        ],
        if (diasValidados.isNotEmpty)
          TablaClimatologia(dias: diasValidados, hoy: hoy),
      ],
    );
  }
}
