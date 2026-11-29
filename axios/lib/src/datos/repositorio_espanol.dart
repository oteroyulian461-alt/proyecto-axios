import 'package:sqlite3/sqlite3.dart';

/// Una palabra del vocabulario español que conoce el sistema.
/// [lema] es el CONCEPTO al que apunta (NAVE, USTEDES, VENIR…).
class PalabraEs {
  final String forma;
  final String lema;
  final String categoria;
  final Set<String> rasgos;

  const PalabraEs(this.forma, this.lema, this.categoria, this.rasgos);

  /// "sg,p3" en la BD → {'sg', 'p3'} en Dart.
  factory PalabraEs.desdeFila(Row f) => PalabraEs(
        f['forma'] as String,
        f['lema'] as String,
        f['categoria'] as String,
        ((f['rasgos'] as String?) ?? '')
            .split(',')
            .map((r) => r.trim())
            .where((r) => r.isNotEmpty)
            .toSet(),
      );
}

/// Regla de conjugación regular: clase (ar/er/ir/*) + terminación.
class Terminacion {
  final String clase;
  final String terminacion;

  /// 'raiz' (lleg-an) o 'infinitivo' (llegar-án).
  final String base;
  final int persona;
  final String numero;
  final String tiempo;

  const Terminacion(this.clase, this.terminacion, this.base, this.persona,
      this.numero, this.tiempo);
}

/// Forma verbal irregular (vendrán, quieren, fue…).
class FormaIrregular {
  final String forma;
  final String infinitivo;
  final int persona;
  final String numero;
  final String tiempo;

  const FormaIrregular(
      this.forma, this.infinitivo, this.persona, this.numero, this.tiempo);
}

/// Palabra numérica ("quince" = 15, "mil" multiplicador, "y" conector).
class PalabraNumerica {
  final String palabra;
  final int valor;
  final String tipo;

  const PalabraNumerica(this.palabra, this.valor, this.tipo);
}

/// Lee todo lo que el sistema sabe del español (vocabulario, morfología y
/// números). Solo lectura: el español no cambia durante el proyecto.
class RepositorioEspanol {
  final Database _db;

  RepositorioEspanol(this._db);

  List<PalabraEs> palabras() => _db
      .select('SELECT forma, lema, categoria, rasgos FROM vocabulario_es')
      .map(PalabraEs.desdeFila)
      .toList();

  List<Terminacion> terminaciones() => [
        for (final f in _db.select('SELECT * FROM terminaciones_es ORDER BY id'))
          Terminacion(
            f['clase'] as String,
            f['terminacion'] as String,
            f['base'] as String,
            f['persona'] as int,
            f['numero'] as String,
            f['tiempo'] as String,
          ),
      ];

  List<FormaIrregular> irregulares() => [
        for (final f in _db.select('SELECT * FROM irregulares_es ORDER BY id'))
          FormaIrregular(
            f['forma'] as String,
            f['infinitivo'] as String,
            f['persona'] as int,
            f['numero'] as String,
            f['tiempo'] as String,
          ),
      ];

  Map<String, PalabraNumerica> numeros() => {
        for (final f in _db.select('SELECT * FROM numeros_es'))
          f['palabra'] as String: PalabraNumerica(
            f['palabra'] as String,
            f['valor'] as int,
            f['tipo'] as String,
          ),
      };
}
