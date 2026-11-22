import '../models/observacion.dart';
import '../models/resumen_diario.dart';

List<ResumenDiarioDia> filtrarDiasRecientes(
  List<ResumenDiarioDia> recientes,
  List<ObservacionDiaria> validados,
) {
  if (recientes.isEmpty) return const [];
  if (validados.isEmpty) return List.unmodifiable(recientes);

  final ultima = validados
      .map((dia) => dia.fecha)
      .reduce((a, b) => a.isAfter(b) ? a : b);
  final limite = DateTime(ultima.year, ultima.month, ultima.day);
  return List.unmodifiable(
    recientes.where((dia) {
      final fecha = DateTime(dia.fecha.year, dia.fecha.month, dia.fecha.day);
      return fecha.isAfter(limite);
    }),
  );
}
