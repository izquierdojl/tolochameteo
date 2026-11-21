import 'package:flutter/foundation.dart';

import 'seccion_app.dart';

class ShellController extends ChangeNotifier {
  SeccionApp _seccion = SeccionApp.inicio;
  final Set<SeccionApp> _visitadas = {SeccionApp.inicio};

  SeccionApp get seccion => _seccion;
  bool visitada(SeccionApp seccion) => _visitadas.contains(seccion);

  void irA(SeccionApp seccion) {
    if (_seccion == seccion) return;
    _seccion = seccion;
    _visitadas.add(seccion);
    notifyListeners();
  }
}
