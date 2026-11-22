import 'package:flutter_test/flutter_test.dart';
import 'package:tolochameteo/core/utilidades/iconos_meteo.dart';

void main() {
  test('clasifica las descripciones habituales de AEMET', () {
    expect(situacionDesdeEstado('11', 'Despejado'), SituacionCielo.despejado);
    expect(
      situacionDesdeEstado('12', 'Poco nuboso'),
      SituacionCielo.pocoNuboso,
    );
    expect(
      situacionDesdeEstado('13', 'Intervalos nubosos'),
      SituacionCielo.pocoNuboso,
    );
    expect(situacionDesdeEstado('14', 'Nuboso'), SituacionCielo.nuboso);
    expect(situacionDesdeEstado('15', 'Muy nuboso'), SituacionCielo.nuboso);
    expect(situacionDesdeEstado('16', 'Cubierto'), SituacionCielo.cubierto);
    expect(
      situacionDesdeEstado('24', 'Nuboso con lluvia escasa'),
      SituacionCielo.lluvia,
    );
    expect(
      situacionDesdeEstado('25', 'Muy nuboso con lluvia escasa'),
      SituacionCielo.lluvia,
    );
    expect(situacionDesdeEstado('52', 'Chubascos'), SituacionCielo.chubascos);
    expect(
      situacionDesdeEstado('34', 'Nuboso con nieve'),
      SituacionCielo.nieve,
    );
    expect(situacionDesdeEstado('62', 'Tormenta'), SituacionCielo.tormenta);
    expect(situacionDesdeEstado('18', 'Niebla'), SituacionCielo.niebla);
  });

  test('poco nuboso no se confunde con nuboso', () {
    expect(
      situacionDesdeEstado('12', 'Poco nuboso'),
      SituacionCielo.pocoNuboso,
    );
    expect(
      situacionDesdeEstado('12', 'Poco nuboso con intervalos'),
      SituacionCielo.pocoNuboso,
    );
  });

  test('detecta la noche por el sufijo del código', () {
    expect(esNoche('11n'), isTrue);
    expect(esNoche('11N'), isTrue);
    expect(esNoche('11'), isFalse);
    expect(esNoche(''), isFalse);
  });

  test('usa el código cuando la descripción viene vacía', () {
    expect(situacionDesdeEstado('14', ''), SituacionCielo.nuboso);
    expect(situacionDesdeEstado('23', ''), SituacionCielo.lluvia);
    expect(situacionDesdeEstado('33', ''), SituacionCielo.nieve);
    expect(situacionDesdeEstado('81', ''), SituacionCielo.tormenta);
  });

  test('el icono cambia entre día y noche para el cielo despejado', () {
    expect(
      iconoDesdeEstado('11', 'Despejado'),
      isNot(iconoDesdeEstado('11n', 'Despejado')),
    );
  });
}
