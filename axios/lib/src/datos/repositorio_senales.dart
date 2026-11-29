import 'package:sqlite3/sqlite3.dart';

/// Una transmisión del registro de señales.
class Senal {
  final int dia;
  final String voz;
  final String transcripcion;
  final String salida;

  const Senal(this.dia, this.voz, this.transcripcion, this.salida);

  @override
  String toString() => 'Día $dia [$voz] $transcripcion → "$salida"';

  /// Dos señales son iguales si tienen el mismo día, voz y transcripción.
  @override
  bool operator ==(Object other) =>
      other is Senal &&
      other.dia == dia &&
      other.voz == voz &&
      other.transcripcion == transcripcion;

  @override
  int get hashCode => Object.hash(dia, voz, transcripcion);
}

/// Señales recibidas y bitácora de archivos cargados.
class RepositorioSenales {
  final Database _db;

  RepositorioSenales(this._db);

  /// Guarda la señal si no estaba ya (cargar dos veces el mismo archivo no
  /// duplica). Devuelve true si era nueva.
  bool guardar(Senal s, String archivo, DateTime fecha) {
    final existe = _db.select(
      'SELECT 1 FROM senales WHERE dia = ? AND voz = ? AND transcripcion = ?',
      [s.dia, s.voz, s.transcripcion],
    ).isNotEmpty;
    if (existe) return false;
    _db.execute(
      'INSERT INTO senales (dia, voz, transcripcion, salida, archivo, fecha_carga) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [s.dia, s.voz, s.transcripcion, s.salida, archivo, fecha.toIso8601String()],
    );
    return true;
  }

  List<Senal> todas() => [
        for (final f in _db.select('SELECT * FROM senales ORDER BY dia, id'))
          Senal(f['dia'] as int, f['voz'] as String,
              f['transcripcion'] as String, f['salida'] as String),
      ];

  /// Señales donde aparece la forma (sola o con afijos: kum → kumesh).
  List<Senal> queContienen(String forma) => todas()
      .where((s) => s.transcripcion.split(' ').any((p) => p.contains(forma)))
      .toList();

  /// Anota en la tabla `cargas` qué archivo se cargó y con qué resultado.
  void registrarCarga(
      String archivo, DateTime fecha, int lineasOk, int lineasError) {
    _db.execute(
      'INSERT INTO cargas (archivo, fecha, lineas_ok, lineas_error) VALUES (?, ?, ?, ?)',
      [archivo, fecha.toIso8601String(), lineasOk, lineasError],
    );
  }
}
