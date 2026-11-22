import 'package:material_ui/material_ui.dart';

class RejillaTarjetasInicio extends StatelessWidget {
  const RejillaTarjetasInicio({
    super.key,
    required this.tarjetas,
    this.espacio = 10,
    this.anchoDosColumnas = 700,
  });

  final List<Widget> tarjetas;
  final double espacio;
  final double anchoDosColumnas;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dosColumnas =
            constraints.maxWidth >= anchoDosColumnas && tarjetas.length > 1;
        if (!dosColumnas) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _conEspacio(tarjetas),
          );
        }

        final izquierda = <Widget>[];
        final derecha = <Widget>[];
        for (var i = 0; i < tarjetas.length; i++) {
          (i.isEven ? izquierda : derecha).add(tarjetas[i]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(children: _conEspacio(izquierda))),
            SizedBox(width: espacio),
            Expanded(child: Column(children: _conEspacio(derecha))),
          ],
        );
      },
    );
  }

  List<Widget> _conEspacio(List<Widget> items) => [
    for (var i = 0; i < items.length; i++) ...[
      if (i > 0) SizedBox(height: espacio),
      items[i],
    ],
  ];
}
