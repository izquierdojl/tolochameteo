import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/estados.dart';
import '../../favoritos/ui/favoritos_controller.dart';
import 'prevision_controller.dart';
import 'widgets/grafico_horas.dart';
import 'widgets/pie_prevision.dart';
import 'widgets/rango_termico_semanal.dart';
import 'widgets/tabla_horas.dart';
import 'widgets/tarjeta_dia.dart';

class PrevisionPantalla extends StatefulWidget {
  const PrevisionPantalla({super.key, required this.alExplorar});

  final VoidCallback alExplorar;

  @override
  State<PrevisionPantalla> createState() => _PrevisionPantallaState();
}

class _PrevisionPantallaState extends State<PrevisionPantalla> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controlador = context.read<PrevisionController>();
      final favoritos = context.read<FavoritosController>();
      if (controlador.municipio == null && favoritos.municipios.isNotEmpty) {
        controlador.seleccionar(favoritos.municipios.first.aMunicipio());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<PrevisionController>();
    final favoritos = context.watch<FavoritosController>();
    final tema = Theme.of(context);
    final municipio = controlador.municipio;
    final favoritosMunicipios = favoritos.municipios;
    final activa = controlador.pestana == 0
        ? controlador.diaria
        : controlador.horaria;
    final activaConDatos =
        activa != null &&
            (controlador.pestana == 0
                ? activa.dias.isNotEmpty
                : activa.horas.isNotEmpty)
        ? activa
        : null;

    return RefreshIndicator(
      onRefresh: controlador.recargar,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Previsión',
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'AEMET, municipio a municipio.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Recargar',
                onPressed: controlador.cargando ? null : controlador.recargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (municipio == null)
            EstadoVacio(
              icono: Icons.location_city_outlined,
              titulo: 'Elige un municipio',
              mensaje:
                  'Añade un municipio a favoritos o búscalo por nombre, '
                  'provincia, comunidad o cerca de ti.',
              accionTexto: 'Explorar municipios',
              alAccion: widget.alExplorar,
            )
          else ...[
            if (favoritosMunicipios.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DropdownButtonFormField<String>(
                  initialValue:
                      favoritosMunicipios.any(
                        (favorito) => favorito.id == municipio.id,
                      )
                      ? municipio.id
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Municipio favorito',
                    prefixIcon: Icon(Icons.star_outline),
                  ),
                  hint: Text(municipio.etiqueta),
                  items: [
                    for (final favorito in favoritosMunicipios)
                      DropdownMenuItem(
                        value: favorito.id,
                        child: Text(favorito.etiqueta),
                      ),
                  ],
                  onChanged: (valor) {
                    if (valor == null) return;
                    final favorito = favoritosMunicipios.firstWhere(
                      (elemento) => elemento.id == valor,
                    );
                    controlador.seleccionar(favorito.aMunicipio());
                  },
                ),
              ),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('7 días'),
                  icon: Icon(Icons.calendar_month_outlined),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('48 horas'),
                  icon: Icon(Icons.schedule_outlined),
                ),
              ],
              selected: {controlador.pestana},
              onSelectionChanged: (seleccion) =>
                  controlador.cambiarPestana(seleccion.first),
            ),
            const SizedBox(height: 12),
            if (controlador.pestana == 0)
              _ContenidoDiario(controlador: controlador)
            else
              _ContenidoHorario(controlador: controlador),
            if (activaConDatos != null)
              PiePrevision(
                fuente: activaConDatos.fuente,
                elaborado: activaConDatos.elaborado,
              ),
          ],
        ],
      ),
    );
  }
}

class _ContenidoDiario extends StatelessWidget {
  const _ContenidoDiario({required this.controlador});

  final PrevisionController controlador;

  @override
  Widget build(BuildContext context) {
    final diaria = controlador.diaria;
    if (controlador.cargandoDiaria && diaria == null) {
      return const EstadoCargando(mensaje: 'Consultando la previsión…');
    }
    if (controlador.errorDiaria != null && diaria == null) {
      return EstadoError(
        mensaje: controlador.errorDiaria!,
        alReintentar: controlador.recargar,
      );
    }
    if (diaria == null || diaria.dias.isEmpty) {
      return const EstadoVacio(
        icono: Icons.event_busy,
        titulo: 'Sin previsión disponible',
        mensaje: 'AEMET no ha devuelto días para este municipio.',
      );
    }
    final rangoSemanal = rangoTermicoSemanal(diaria.dias);
    return Column(
      children: [
        for (var i = 0; i < diaria.dias.length; i++) ...[
          TarjetaDia(
            dia: diaria.dias[i],
            indice: i,
            rangoSemanal: rangoSemanal,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ContenidoHorario extends StatelessWidget {
  const _ContenidoHorario({required this.controlador});

  final PrevisionController controlador;

  @override
  Widget build(BuildContext context) {
    final horaria = controlador.horaria;
    if (controlador.cargandoHoraria && horaria == null) {
      return const EstadoCargando(mensaje: 'Consultando las próximas horas…');
    }
    if (controlador.errorHoraria != null && horaria == null) {
      return EstadoError(
        mensaje: controlador.errorHoraria!,
        alReintentar: controlador.recargar,
      );
    }
    if (horaria == null || horaria.horas.isEmpty) {
      return const EstadoVacio(
        icono: Icons.schedule,
        titulo: 'Sin previsión horaria',
        mensaje: 'AEMET no ha devuelto horas para este municipio.',
      );
    }
    return Column(
      children: [
        GraficoHoras(horas: horaria.horas),
        const SizedBox(height: 10),
        TablaHoras(horas: horaria.horas),
      ],
    );
  }
}
