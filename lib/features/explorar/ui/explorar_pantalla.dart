import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/models/estacion.dart';
import '../../../core/models/favorito.dart';
import '../../../core/models/municipio.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/widgets/estados.dart';
import '../../estaciones/ui/observacion_controller.dart';
import '../../prevision/ui/prevision_controller.dart';
import 'explorar_controller.dart';

class ExplorarPantalla extends StatefulWidget {
  const ExplorarPantalla({
    super.key,
    required this.alVerMunicipio,
    required this.alVerEstacion,
  });

  final VoidCallback alVerMunicipio;
  final VoidCallback alVerEstacion;

  @override
  State<ExplorarPantalla> createState() => _ExplorarPantallaState();
}

class _ExplorarPantallaState extends State<ExplorarPantalla> {
  final TextEditingController _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _usarUbicacion(ExplorarController controlador) async {
    await controlador.usarUbicacion();
    if (!mounted) return;
    final mensaje = controlador.mensajeUbicacion;
    if (mensaje != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensaje)));
    }
  }

  void _verMunicipio(Municipio municipio) {
    final controlador = context.read<PrevisionController>();
    controlador.seleccionar(municipio, cargarAhora: false);
    controlador.cargar();
    widget.alVerMunicipio();
  }

  void _verEstacion(Estacion estacion) {
    final controlador = context.read<ObservacionController>();
    controlador.seleccionar(estacion, cargar: false);
    controlador.cargar();
    widget.alVerEstacion();
  }

  @override
  Widget build(BuildContext context) {
    final controlador = context.watch<ExplorarController>();
    final tema = Theme.of(context);
    final esMunicipio = controlador.tipo == TipoFavorito.municipio;
    final resultados = esMunicipio
        ? controlador.municipios.length
        : controlador.estaciones.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explorar',
                style: tema.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Municipios y estaciones por nombre, provincia, comunidad o '
                'cerca de ti.',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<TipoFavorito>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: TipoFavorito.municipio,
                    label: Text('Municipios'),
                    icon: Icon(Icons.location_city_outlined),
                  ),
                  ButtonSegment(
                    value: TipoFavorito.estacion,
                    label: Text('Estaciones'),
                    icon: Icon(Icons.sensors),
                  ),
                ],
                selected: {controlador.tipo},
                onSelectionChanged: (seleccion) =>
                    controlador.cambiarTipo(seleccion.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _texto,
                onChanged: controlador.buscar,
                decoration: InputDecoration(
                  hintText: esMunicipio
                      ? 'Buscar municipio…'
                      : 'Buscar estación o indicativo…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _texto.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          onPressed: () {
                            _texto.clear();
                            controlador.buscar('');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _FiltroDropdown(
                      etiqueta: 'Comunidad',
                      valor: controlador.comunidad,
                      elementos: controlador.comunidades,
                      alCambiar: (valor) {
                        controlador.filtrarComunidad(valor);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _FiltroDropdown(
                      etiqueta: 'Provincia',
                      valor: controlador.provincia,
                      elementos: controlador.provincias,
                      alCambiar: (valor) {
                        controlador.filtrarProvincia(valor);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (controlador.posicion == null)
                    FilledButton.tonalIcon(
                      onPressed: controlador.cargandoUbicacion
                          ? null
                          : () => _usarUbicacion(controlador),
                      icon: controlador.cargandoUbicacion
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: const Text('Cerca de mí'),
                    )
                  else
                    Chip(
                      avatar: const Icon(Icons.my_location, size: 16),
                      label: const Text('Ordenado por cercanía'),
                      onDeleted: controlador.quitarUbicacion,
                      deleteIcon: const Icon(Icons.close, size: 16),
                    ),
                  const Spacer(),
                  Text(
                    '$resultados resultados',
                    style: tema.textTheme.labelSmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (controlador.mensajeUbicacion != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    controlador.mensajeUbicacion!,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: controlador.posicion != null
                          ? tema.colorScheme.onSurfaceVariant
                          : tema.colorScheme.error,
                    ),
                  ),
                ),
              if (controlador.texto.isNotEmpty ||
                  controlador.comunidad != null ||
                  controlador.provincia != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      _texto.clear();
                      controlador.limpiarFiltros();
                    },
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('Limpiar filtros'),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: esMunicipio
              ? _ListaMunicipios(controlador: controlador, alVer: _verMunicipio)
              : _ListaEstaciones(controlador: controlador, alVer: _verEstacion),
        ),
      ],
    );
  }
}

class _FiltroDropdown extends StatelessWidget {
  const _FiltroDropdown({
    required this.etiqueta,
    required this.valor,
    required this.elementos,
    required this.alCambiar,
  });

  final String etiqueta;
  final String? valor;
  final List<String> elementos;
  final ValueChanged<String?> alCambiar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: etiqueta,
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: valor,
          hint: Text(
            'Todas',
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          items: [
            DropdownMenuItem<String>(
              value: null,
              child: Text('Todas', style: tema.textTheme.bodySmall),
            ),
            for (final elemento in elementos)
              DropdownMenuItem<String>(
                value: elemento,
                child: Text(
                  elemento,
                  overflow: TextOverflow.ellipsis,
                  style: tema.textTheme.bodySmall,
                ),
              ),
          ],
          onChanged: alCambiar,
        ),
      ),
    );
  }
}

class _ListaMunicipios extends StatelessWidget {
  const _ListaMunicipios({required this.controlador, required this.alVer});

  final ExplorarController controlador;
  final ValueChanged<Municipio> alVer;

  @override
  Widget build(BuildContext context) {
    final resultados = controlador.municipios;
    if (resultados.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: EstadoVacio(
          icono: Icons.search_off,
          titulo: 'Sin resultados',
          mensaje: 'Prueba con otro nombre, provincia o comunidad.',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: resultados.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final municipio = resultados[index];
        final distancia = controlador.distanciaMunicipio(municipio);
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                Icons.location_city_outlined,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            title: Text(
              municipio.nombre,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              [
                municipio.provincia,
                municipio.comunidad,
                if (distancia != null) formatearDistancia(distancia),
              ].join(' · '),
            ),
            trailing: IconButton(
              tooltip: controlador.esFavoritoMunicipio(municipio.id)
                  ? 'Quitar de favoritos'
                  : 'Añadir a favoritos',
              onPressed: () async {
                await controlador.alternarMunicipio(municipio);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      controlador.esFavoritoMunicipio(municipio.id)
                          ? '${municipio.nombre} añadido a favoritos.'
                          : '${municipio.nombre} quitado de favoritos.',
                    ),
                  ),
                );
              },
              icon: Icon(
                controlador.esFavoritoMunicipio(municipio.id)
                    ? Icons.star
                    : Icons.star_border,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            onTap: () => alVer(municipio),
          ),
        );
      },
    );
  }
}

class _ListaEstaciones extends StatelessWidget {
  const _ListaEstaciones({required this.controlador, required this.alVer});

  final ExplorarController controlador;
  final ValueChanged<Estacion> alVer;

  @override
  Widget build(BuildContext context) {
    final resultados = controlador.estaciones;
    if (resultados.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: EstadoVacio(
          icono: Icons.search_off,
          titulo: 'Sin resultados',
          mensaje: 'Prueba con otro nombre, provincia o comunidad.',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: resultados.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final estacion = resultados[index];
        final distancia = controlador.distanciaEstacion(estacion);
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                Icons.sensors,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            title: Text(
              estacion.nombre,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              [
                estacion.provincia,
                '${estacion.altitud} m',
                if (distancia != null) formatearDistancia(distancia),
              ].join(' · '),
            ),
            trailing: IconButton(
              tooltip: controlador.esFavoritoEstacion(estacion.id)
                  ? 'Quitar de favoritos'
                  : 'Añadir a favoritos',
              onPressed: () async {
                await controlador.alternarEstacion(estacion);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      controlador.esFavoritoEstacion(estacion.id)
                          ? '${estacion.nombre} añadida a favoritos.'
                          : '${estacion.nombre} quitada de favoritos.',
                    ),
                  ),
                );
              },
              icon: Icon(
                controlador.esFavoritoEstacion(estacion.id)
                    ? Icons.star
                    : Icons.star_border,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            onTap: () => alVer(estacion),
          ),
        );
      },
    );
  }
}
