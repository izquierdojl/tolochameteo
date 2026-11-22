List<T> masRecientePrimero<T>(List<T> items, DateTime Function(T) fecha) {
  final copia = [...items];
  copia.sort((a, b) => fecha(b).compareTo(fecha(a)));
  return copia;
}
