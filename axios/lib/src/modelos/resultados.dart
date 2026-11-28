/// Objetos de resultado que viajan entre fases y hacia la interfaz.
library;

/// Una palabra que el corrector cambió.
class Correccion {
  final String original;
  final String corregida;
  final int distancia;

  const Correccion(this.original, this.corregida, this.distancia);

  @override
  String toString() => '$original → $corregida (distancia $distancia)';
}

/// Salida de cada fase, para el modo `--traza`.
class Traza {
  final List<(String, String)> _pasos = [];

  void anotar(String fase, Object? salida) => _pasos.add((fase, '$salida'));

  List<(String, String)> get pasos => List.unmodifiable(_pasos);
}

/// Veredicto de un validador de Kethari u Ozh.
class ResultadoValidacion {
  final bool valida;
  final String detalle;

  const ResultadoValidacion(this.valida, this.detalle);

  @override
  String toString() => '${valida ? 'VÁLIDA' : 'INVÁLIDA'}: $detalle';
}

/// Lo que el traductor devuelve por cada pregunta.
class ResultadoTraduccion {
  final int idPregunta;
  final bool aprobada;
  final String? kethari;
  final String? ozh;
  final String? motivo;
  final List<Correccion> correcciones;
  final Traza traza;

  const ResultadoTraduccion({
    required this.idPregunta,
    required this.aprobada,
    this.kethari,
    this.ozh,
    this.motivo,
    this.correcciones = const [],
    required this.traza,
  });
}