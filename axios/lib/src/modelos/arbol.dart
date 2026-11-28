/// Representación intermedia (fase 6).
///
/// Describe la oración con CONCEPTOS (NAVE, VENIR, USTEDES…), nunca con
/// palabras del español, de Kethari ni de Ozh. Así los dos generadores
/// parten del mismo árbol y ninguno depende del otro.
library;

enum TipoOracion { afirmativa, preguntaSiNo, preguntaAbierta }

enum Tiempo { pasado, presente, futuro }

enum Numero { singular, plural }

/// Un sintagma nominal: pronombre o sustantivo (con cantidad y poseedor).
class Entidad {
  final String concepto;
  final bool esPronombre;
  final int persona;
  final Numero numero;
  final int? cantidad;
  final Entidad? posesor;

  const Entidad({
    required this.concepto,
    this.esPronombre = false,
    this.persona = 3,
    this.numero = Numero.singular,
    this.cantidad,
    this.posesor,
  });

  String describir() {
    final partes = <String>[
      concepto,
      if (esPronombre) 'pronombre',
      numero.name,
      if (cantidad != null) 'cantidad=$cantidad',
      if (posesor != null) 'de ${posesor!.concepto}',
    ];
    return partes.join(', ');
  }
}

/// La oración completa, independiente de cualquier lengua.
class Oracion {
  final TipoOracion tipo;
  final String predicado;
  final Tiempo tiempo;
  final bool negada;

  /// QUE, CUANDO, DONDE, CUANTOS o QUIEN (null si no hay).
  final String? interrogativo;

  /// null solo cuando el sujeto es el propio interrogativo ("¿Quién…?").
  final Entidad? sujeto;
  final Entidad? objeto;

  /// true si el español omitió el sujeto ("¿Cuándo llegan?").
  final bool sujetoOmitido;

  const Oracion({
    required this.tipo,
    required this.predicado,
    required this.tiempo,
    this.negada = false,
    this.interrogativo,
    this.sujeto,
    this.objeto,
    this.sujetoOmitido = false,
  });

  bool get esPregunta => tipo != TipoOracion.afirmativa;

  String describir() {
    final b = StringBuffer()
      ..writeln('Oracion(${tipo.name})')
      ..writeln('  predicado: $predicado, tiempo: ${tiempo.name}, negada: $negada');
    if (interrogativo != null) b.writeln('  interrogativo: $interrogativo');
    final sujetoTexto = sujeto?.describir() ?? '(lo cubre el interrogativo)';
    b.writeln('  sujeto: $sujetoTexto${sujetoOmitido ? '  [omitido en español]' : ''}');
    if (objeto != null) b.writeln('  objeto: ${objeto!.describir()}');
    return b.toString().trimRight();
  }
}