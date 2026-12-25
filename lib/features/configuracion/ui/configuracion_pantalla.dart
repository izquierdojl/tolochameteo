import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/estados.dart';
import '../../actualizaciones/ui/widgets/tarjeta_actualizaciones.dart';
import '../../avisos/ui/avisos_controller.dart';
import '../../avisos/ui/notificaciones_avisos_pantalla.dart';
import 'acerca_de_pantalla.dart';
import 'configuracion_controller.dart';

class ConfiguracionPantalla extends StatefulWidget {
  const ConfiguracionPantalla({super.key});

  @override
  State<ConfiguracionPantalla> createState() => _ConfiguracionPantallaState();
}

class _ConfiguracionPantallaState extends State<ConfiguracionPantalla> {
  late final TextEditingController _apiKey;
  late final TextEditingController _servidorUrl;
  late final TextEditingController _servidorToken;
  bool _oculta = true;
  bool _ocultaToken = true;
  double? _radioAvisos;

  @override
  void initState() {
    super.initState();
    final config = context.read<ConfiguracionController>();
    _apiKey = TextEditingController(text: config.apiKey);
    _servidorUrl = TextEditingController(
      text: config.servidorUrl.isNotEmpty
          ? config.servidorUrl
          : (config.servidorRelativoPorDefecto
                ? ''
                : config.servidorPorDefecto),
    );
    _servidorToken = TextEditingController(text: config.servidorToken);
  }

  @override
  void dispose() {
    _apiKey.dispose();
    _servidorUrl.dispose();
    _servidorToken.dispose();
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
    final avisos = context.watch<AvisosController>();
    final radioAvisos = _radioAvisos ?? avisos.radioKm;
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
          'Clave de AEMET, servidor central, apariencia y fuentes de datos.',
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
                const SizedBox(height: 12),
                if (config.servidorDisponible)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: tema.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.dns_outlined,
                          size: 20,
                          color: tema.colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Modo servidor activo: la clave de AEMET se '
                            'gestiona en tu servidor. La clave local no se usa.',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  TextField(
                    controller: _apiKey,
                    obscureText: _oculta,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Clave de API',
                      hintText: 'Pega solo el token que empieza por eyJ',
                      helperText: 'Token JWT de AEMET: empieza por eyJ y tiene dos puntos. Sin texto de correos ni espacios.',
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
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _TarjetaServidor(
          config: config,
          url: _servidorUrl,
          token: _servidorToken,
          ocultaToken: _ocultaToken,
          alAlternarToken: () => setState(() => _ocultaToken = !_ocultaToken),
        ),
        const SizedBox(height: 16),
        const TarjetaActualizaciones(),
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
                      Icons.warning_amber_outlined,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Avisos de AEMET',
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Los avisos oficiales no necesitan clave. Un favorito '
                  '«afectado» está dentro de la zona del aviso; «cerca» está '
                  'fuera pero a menos del radio elegido.',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.radar, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Radio de avisos cercanos',
                        style: tema.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '${radioAvisos.round()} km',
                      style: tema.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: radioAvisos,
                  min: 0,
                  max: 50,
                  divisions: 10,
                  label: '${radioAvisos.round()} km',
                  onChanged: (valor) => setState(() => _radioAvisos = valor),
                  onChangeEnd: (valor) => avisos.cambiarRadio(valor),
                ),
                Text(
                  '0 km muestra solo los avisos cuya zona contiene el '
                  'favorito. El radio no cambia los avisos «afectados».',
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificacionesAvisosPantalla(),
                      ),
                    ),
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Notificaciones de avisos'),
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

class _TarjetaServidor extends StatelessWidget {
  const _TarjetaServidor({
    required this.config,
    required this.url,
    required this.token,
    required this.ocultaToken,
    required this.alAlternarToken,
  });

  final ConfiguracionController config;
  final TextEditingController url;
  final TextEditingController token;
  final bool ocultaToken;
  final VoidCallback alAlternarToken;

  Future<void> _guardar(BuildContext context, {bool activo = true}) async {
    final correcto = await config.guardarServidor(
      activo: activo,
      url: url.text,
      token: token.text,
    );
    if (!context.mounted) return;
    if (correcto) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            activo ? 'Servidor guardado.' : 'Servidor desactivado.',
          ),
        ),
      );
    } else if (config.mensajeServidor != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(config.mensajeServidor!)));
    }
  }

  Future<void> _probar(BuildContext context) async {
    final correcto = await config.guardarServidor(
      activo: true,
      url: url.text,
      token: token.text,
    );
    if (!correcto || !context.mounted) return;
    await config.probarServidor();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.dns_outlined, color: tema.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Servidor central (opcional)',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (config.usarServidor)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      config.faltaTokenServidor
                          ? Icons.key_off_outlined
                          : Icons.check_circle,
                      size: 16,
                    ),
                    label: Text(
                      config.faltaTokenServidor ? 'Falta el token' : 'Activo',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'La clave de AEMET se queda en tu servidor. Aquí solo guardas '
              'la URL y el token familiar. Así no tienes que repetir la clave '
              'en cada dispositivo.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            if (config.servidorPorDefecto.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.public, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Servidor por defecto: ${config.servidorPorDefecto}',
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse(config.servidorPorDefecto),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Abrir'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Usar servidor central'),
              subtitle: Text(
                config.esServidorMismoOrigen
                    ? 'Mismo origen web: usa el servidor que sirve esta app.'
                    : 'La app pedirá la URL y el token una sola vez.',
              ),
              value: config.usarServidor,
              onChanged: (valor) => _guardar(context, activo: valor),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: 'URL del servidor',
                hintText: 'https://meteo.jlizquierdo.com',
                helperText: config.servidorRelativoPorDefecto
                    ? 'Déjala vacía para usar el mismo dominio web.'
                    : 'Sin barra final. Ejemplo: https://meteo.jlizquierdo.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: token,
              obscureText: ocultaToken,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'Token familiar',
                hintText: 'El PROXY_TOKEN configurado en el servidor',
                helperText: 'Se guarda solo en este dispositivo. No es la clave de AEMET.',
                suffixIcon: IconButton(
                  tooltip: ocultaToken ? 'Mostrar token' : 'Ocultar token',
                  onPressed: alAlternarToken,
                  icon: Icon(
                    ocultaToken ? Icons.visibility : Icons.visibility_off,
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
                  onPressed: config.probandoServidor
                      ? null
                      : () => _guardar(context),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Guardar servidor'),
                ),
                FilledButton.tonalIcon(
                  onPressed: config.probandoServidor
                      ? null
                      : () => _probar(context),
                  icon: config.probandoServidor
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_tethering),
                  label: const Text('Probar servidor'),
                ),
                if (config.usarServidor)
                  TextButton.icon(
                    onPressed: config.probandoServidor
                        ? null
                        : () => _guardar(context, activo: false),
                    icon: const Icon(Icons.link_off),
                    label: const Text('Desactivar'),
                  ),
              ],
            ),
            if (config.mensajeServidor != null) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    config.servidorCorrecto
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                    size: 18,
                    color: config.servidorCorrecto
                        ? Colors.green
                        : tema.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      config.mensajeServidor!,
                      style: tema.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'El servidor debe ser de confianza: guarda la clave de AEMET y '
              'el token familiar. Usa HTTPS y no compartas el token.',
              style: tema.textTheme.labelSmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
