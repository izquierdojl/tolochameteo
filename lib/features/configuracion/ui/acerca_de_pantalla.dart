import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../actualizaciones/ui/actualizaciones_controller.dart';
import '../../actualizaciones/ui/widgets/comprobar_actualizaciones.dart';

class AcercaDePantalla extends StatefulWidget {
  const AcercaDePantalla({super.key});

  @override
  State<AcercaDePantalla> createState() => _AcercaDePantallaState();
}

class _AcercaDePantallaState extends State<AcercaDePantalla> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (!mounted) return;
      setState(() => _version = '${info.version}+${info.buildNumber}');
    });
  }

  Future<void> _abrir(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final compruebaVersiones = context
        .watch<ActualizacionesController>()
        .soportado;
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Image.asset(
              'assets/branding/app_icon.png',
              width: 96,
              height: 96,
              errorBuilder: (_, _, _) => Icon(
                Icons.cloudy_snowing,
                size: 96,
                color: tema.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'TolochaMeteo',
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              _version.isEmpty ? 'Cargando versión…' : 'Versión $_version',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const ComprobarActualizaciones(),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Previsión y datos meteorológicos de AEMET, con favoritos, '
                'previsión municipal por días y horas, observación de '
                'estaciones, avisos oficiales filtrados por tus favoritos y '
                'mapas de radar. Una app multiplataforma hecha con Flutter.',
                style: tema.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Datos de AEMET'),
                  subtitle: const Text(
                    '© AEMET. Autorizado el uso de la información y su '
                    'reproducción citando a AEMET como autora.',
                  ),
                  onTap: () => _abrir('https://www.aemet.es/es/nota_legal'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Licencias de software'),
                  subtitle: const Text('Paquetes de Flutter y Dart utilizados'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'TolochaMeteo',
                    applicationVersion: _version,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.copyright_outlined),
                  title: const Text('Licencia MIT'),
                  subtitle: const Text(
                    'Código abierto; los datos de AEMET, OpenStreetMap y '
                    'RainViewer mantienen sus condiciones.',
                  ),
                  onTap: () => _abrir(
                    'https://github.com/izquierdojl/tolochameteo/blob/main/LICENSE',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacidad'),
                  subtitle: Text(
                    'Sin cuentas, sin telemetría y sin backend propio. Los '
                    'favoritos, la clave de AEMET y las preferencias de '
                    'notificaciones se guardan en el dispositivo.'
                    '${compruebaVersiones ? ' La app consulta en GitHub si hay '
                              'una versión nueva, sin enviar tus datos; puedes '
                              'desactivarlo en Ajustes.' : ''}',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: const Text('Avisos de AEMET'),
                  subtitle: const Text(
                    'Plan Meteoalerta. Los avisos se filtran en el dispositivo '
                    'y no sustituyen a los canales oficiales de emergencia.',
                  ),
                  onTap: () => _abrir(
                    'https://www.aemet.es/es/eltiempo/prediccion/avisos',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: const Text('OpenStreetMap'),
                  subtitle: const Text('© OpenStreetMap contributors (ODbL)'),
                  onTap: () =>
                      _abrir('https://www.openstreetmap.org/copyright'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.radar),
                  title: const Text('RainViewer'),
                  subtitle: const Text('Radar global de lluvia'),
                  onTap: () => _abrir('https://www.rainviewer.com/'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: () =>
                  _abrir('https://github.com/izquierdojl/tolochameteo'),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Código en GitHub'),
            ),
          ),
        ],
      ),
    );
  }
}
