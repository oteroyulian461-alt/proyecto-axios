/// Tipos de token que produce el autómata léxico del español.
enum TipoToken {
  palabra,
  numero,
  abreInterrogacion,
  cierraInterrogacion,
  desconocido,
  fin,
}

/// Un token con su posición en el texto normalizado (exigido por la rúbrica).
class Token {
  final TipoToken tipo;
  final String lexema;
  final int posicion;

  const Token(this.tipo, this.lexema, this.posicion);

  Token conLexema(String nuevo) => Token(tipo, nuevo, posicion);

  @override
  String toString() => '${tipo.name}("$lexema")@$posicion';
}