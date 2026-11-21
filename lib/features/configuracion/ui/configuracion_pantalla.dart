import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/estados.dart';
import 'acerca_de_pantalla.dart';
import 'configuracion_controller.dart';

class ConfiguracionPantalla extends StatefulWidget {
  const ConfiguracionPantalla({super.key});

  @override
  State<ConfiguracionPantalla> createState() => _ConfiguracionPantallaState();
}

class _ConfiguracionPantallaState extends State<ConfiguracionPantalla> {
  late final TextEditingController _apiKey;
  bool _oculta = true;

  @override
  void initState() {
    super.initState();
    _apiKey = TextEditingController(
      text: context.read<ConfiguracionController>().apiKey,
    );
  }

  @override
  void dispose() {
    _apiKey.dispose();
    super.dispose();
  }

  Future<void> _abrir(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo abrir $url')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfiguracionController>();
    final tema = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Ajustes',
          style: tema.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Clave de AEMET, apariencia y fuentes de datos.',
          style: tema.textTheme.bodyMedium?.copyWith(
            color: tema.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.vpn_key_outlined,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'AEMET OpenData',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'La previsión municipal funciona sin clave. Para las '
                  'estaciones y sus datos de observación necesitas una clave '
                  'gratuita de AEMET OpenData. Se guarda solo en este '
                  'dispositivo.',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _apiKey,
                  obscureText: _oculta,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: 'Clave de API',
                    hintText: 'Pega aquí tu clave de AEMET',
                    suffixIcon: IconButton(
                      tooltip: _oculta ? 'Mostrar clave' : 'Ocultar clave',
                      onPressed: () => setState(() => _oculta = !_oculta),
                      icon: Icon(
                        _oculta ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: config.probando
                          ? null
                          : () async {
                              await config.guardarApiKey(_apiKey.text);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Clave guardada.'),
                                ),
                              );
                            },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Guardar'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: config.probando
                          ? null
                          : () async {
                              await config.guardarApiKey(_apiKey.text);
                              await config.probarApiKey();
                            },
                      icon: config.probando
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering),
                      label: const Text('Probar'),
                    ),
                    TextButton.icon(
                      onPressed: () => _abrir(
                        'https://opendata.aemet.es/centrodedescargas/altaUsuario',
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Solicitar clave'),
                    ),
                  ],
                ),
                if (config.mensajePrueba != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        config.pruebaCorrecta
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                        size: 18,
                        color: config.pruebaCorrecta
                            ? Colors.green
                            : tema.colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          config.mensajePrueba!,
                          style: tema.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.palette_outlined,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Apariencia',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistema'),
                      icon: Icon(Icons.brightness_auto_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Claro'),
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Oscuro'),
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                  ],
                  selected: {config.tema},
                  onSelectionChanged: (seleccion) =>
                      config.cambiarTema(seleccion.first),
                ),
                const SizedBox(height: 8),
                Text(
                  'El tema claro y oscuro siguen la paleta pine/ochre/moss de '
                  'los proyectos Tolocha, con tipografía Inter.',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.public_outlined,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Fuentes de datos',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const DatoLinea(
                  etiqueta: 'Previsión y observación',
                  valor: 'AEMET',
                  icono: Icons.cloud_outlined,
                ),
                const DatoLinea(
                  etiqueta: 'Radar animado',
                  valor: 'RainViewer',
                  icono: Icons.radar,
                ),
                const DatoLinea(
                  etiqueta: 'Mapa base',
                  valor: 'OpenStreetMap',
                  icono: Icons.map_outlined,
                ),
                const DatoLinea(
                  etiqueta: 'Municipios',
                  valor: 'INE · IGN',
                  icono: Icons.location_city_outlined,
                ),
                const SizedBox(height: 8),
                Text(
                  'Datos de AEMET reutilizados citando a AEMET como autora. '
                  'Los mapas de OpenStreetMap se muestran con su atribución '
                  'visible. RainViewer se usa para el radar global.',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          _abrir('https://www.aemet.es/es/nota_legal'),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Nota legal AEMET'),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _abrir('https://www.openstreetmap.org/copyright'),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('OpenStreetMap'),
                    ),
                    TextButton.icon(
                      onPressed: () => _abrir('https://www.rainviewer.com/'),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('RainViewer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Acerca de TolochaMeteo'),
            subtitle: const Text('Versión, privacidad y licencias'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AcercaDePantalla()),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Sin cuentas, sin telemetría. Tus favoritos y tu clave se quedan '
            'en este dispositivo.',
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
