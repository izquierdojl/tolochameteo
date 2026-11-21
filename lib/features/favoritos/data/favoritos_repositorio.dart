import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/favorito.dart';

class FavoritosRepositorio {
  static const _clave = 'favoritos_v1';

  Future<List<Favorito>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_clave);
    if (texto == null || texto.isEmpty) return [];
    try {
      final datos = jsonDecode(texto) as List<dynamic>;
      return datos
          .whereType<Map<String, dynamic>>()
          .map(Favorito.desdeJson)
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<void> guardar(List<Favorito> favoritos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _clave,
      jsonEncode(favoritos.map((favorito) => favorito.aJson()).toList()),
    );
  }
}
