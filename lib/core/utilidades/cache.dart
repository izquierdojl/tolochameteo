class CacheTemporal<T> {
  CacheTemporal({required this.duracion});

  final Duration duracion;
  final Map<String, _Entrada<T>> _entradas = {};

  T? obtener(String clave) {
    final entrada = _entradas[clave];
    if (entrada == null) return null;
    if (DateTime.now().difference(entrada.guardado) > duracion) {
      _entradas.remove(clave);
      return null;
    }
    return entrada.valor;
  }

  void guardar(String clave, T valor) {
    _entradas[clave] = _Entrada(valor, DateTime.now());
  }

  void limpiar() => _entradas.clear();
}

class _Entrada<T> {
  const _Entrada(this.valor, this.guardado);
  final T valor;
  final DateTime guardado;
}
