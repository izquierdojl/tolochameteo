import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/models/favorito.dart';
import '../../features/avisos/ui/avisos_controller.dart';
import '../../features/avisos/ui/avisos_pantalla.dart';
import '../../features/configuracion/ui/configuracion_pantalla.dart';
import '../../features/estaciones/ui/estaciones_pantalla.dart';
import '../../features/estaciones/ui/observacion_controller.dart';
import '../../features/explorar/ui/explorar_controller.dart';
import '../../features/explorar/ui/explorar_pantalla.dart';
import '../../features/inicio/ui/inicio_pantalla.dart';
import '../../features/mapas/ui/mapas_pantalla.dart';
import '../../features/prevision/ui/prevision_controller.dart';
import '../../features/prevision/ui/prevision_pantalla.dart';
import 'cabecera_tolocha.dart';
import 'menu_lateral.dart';
import 'seccion_app.dart';
import 'shell_controller.dart';

class ShellPantalla extends StatefulWidget {
  const ShellPantalla({super.key});

  @override
  State<ShellPantalla> createState() => _ShellPantallaState();
}

class _ShellPantallaState extends State<ShellPantalla> {
  late final ShellController _shell;

  @override
  void initState() {
    super.initState();
    _shell = ShellController();
  }

  @override
  void dispose() {
    _shell.dispose();
    super.dispose();
  }

  void _irA(SeccionApp seccion) => _shell.irA(seccion);

  void _verMunicipio(Favorito favorito) {
    final controlador = context.read<PrevisionController>();
    controlador.seleccionar(favorito.aMunicipio(), cargarAhora: false);
    controlador.cargar();
    _irA(SeccionApp.prevision);
  }

  void _verEstacion(Favorito favorito) {
    final controlador = context.read<ObservacionController>();
    controlador.seleccionar(favorito.aEstacion(), cargar: false);
    controlador.cargar();
    _irA(SeccionApp.estaciones);
  }

  void _explorar(TipoFavorito tipo) {
    context.read<ExplorarController>().cambiarTipo(tipo);
    _irA(SeccionApp.explorar);
  }

  Widget _construir(SeccionApp seccion) => switch (seccion) {
    SeccionApp.inicio => InicioPantalla(
      alVerMunicipio: _verMunicipio,
      alVerEstacion: _verEstacion,
      alExplorar: _explorar,
      alAjustes: () => _irA(SeccionApp.ajustes),
      alAvisos: () => _irA(SeccionApp.avisos),
    ),
    SeccionApp.avisos => AvisosPantalla(
      alExplorar: () => _explorar(TipoFavorito.municipio),
    ),
    SeccionApp.prevision => PrevisionPantalla(
      alExplorar: () => _explorar(TipoFavorito.municipio),
    ),
    SeccionApp.estaciones => EstacionesPantalla(
      alExplorar: () => _explorar(TipoFavorito.estacion),
      alAjustes: () => _irA(SeccionApp.ajustes),
    ),
    SeccionApp.mapas => const MapasPantalla(),
    SeccionApp.explorar => ExplorarPantalla(
      alVerMunicipio: () => _irA(SeccionApp.prevision),
      alVerEstacion: () => _irA(SeccionApp.estaciones),
    ),
    SeccionApp.ajustes => const ConfiguracionPantalla(),
  };

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _shell,
      child: Consumer<ShellController>(
        builder: (context, shell, _) {
          final avisos = context.watch<AvisosController>();
          return LayoutBuilder(
            builder: (context, constraints) {
              final ancho = constraints.maxWidth >= 900;
              final cuerpo = IndexedStack(
                index: SeccionApp.values.indexOf(shell.seccion),
                children: [
                  for (final seccion in SeccionApp.values)
                    if (shell.visitada(seccion))
                      _construir(seccion)
                    else
                      const SizedBox.shrink(),
                ],
              );

              if (ancho) {
                return Scaffold(
                  appBar: AppBar(title: const CabeceraTolocha()),
                  body: Row(
                    children: [
                      SizedBox(
                        width: 300,
                        child: MenuLateral(
                          seccion: shell.seccion,
                          onSeleccionar: _irA,
                          avisosCount: avisos.avisos.length,
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: cuerpo),
                    ],
                  ),
                );
              }

              return Scaffold(
                appBar: AppBar(title: const CabeceraTolocha()),
                drawer: MenuLateral(
                  seccion: shell.seccion,
                  avisosCount: avisos.avisos.length,
                  onSeleccionar: (seccion) {
                    _irA(seccion);
                    Navigator.of(context).pop();
                  },
                ),
                body: cuerpo,
              );
            },
          );
        },
      ),
    );
  }
}
