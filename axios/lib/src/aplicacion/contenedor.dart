import '../alien/conversor_numeros.dart';
import '../alien/generador_kethari.dart';
import '../alien/generador_ozh.dart';
import '../alien/lexer_alien.dart';
import '../alien/validador_kethari.dart';
import '../alien/validador_ozh.dart';
import '../datos/base_datos.dart';
import '../datos/repositorio_espanol.dart';
import '../datos/repositorio_lexico.dart';
import '../datos/repositorio_preguntas.dart';
import '../datos/repositorio_reglas.dart';
import '../datos/repositorio_senales.dart';
import '../espanol/corrector.dart';
import '../espanol/diccionario_espanol.dart';
import '../espanol/lexer_espanol.dart';
import '../espanol/morfologia_verbal.dart';
import '../espanol/normalizador.dart';
import '../espanol/numeros_en_letras.dart';
import '../espanol/parser_espanol.dart';
import 'cargador_archivos.dart';
import 'traductor.dart';

/// Raíz de composición: el ÚNICO lugar que sabe cómo se conectan las piezas.
/// Cada clase recibe lo que necesita por el constructor (inyección de
/// dependencias), así se pueden probar por separado.
class Contenedor {
  final BaseDatos bd;

  Contenedor(this.bd);

  late final lexico = RepositorioLexico(bd.conexion);
  late final reglas = RepositorioReglas(bd.conexion);
  late final espanol = RepositorioEspanol(bd.conexion);
  late final senales = RepositorioSenales(bd.conexion);
  late final preguntas = RepositorioPreguntas(bd.conexion);

  /// Se construye cada vez para que lea el léxico más reciente de la BD.
  Traductor traductor() {
    final diccionario = DiccionarioEspanol(espanol.palabras());
    final numerosEs = espanol.numeros();
    final morfologia = MorfologiaVerbal(
      verbos: diccionario.verbos(),
      terminaciones: espanol.terminaciones(),
      irregulares: espanol.irregulares(),
    );
    final vocabulario = {
      ...diccionario.formas,
      ...morfologia.formasConocidas(),
      ...numerosEs.keys,
    };
    final numerosAlien = ConversorNumerosAlien(reglas);
    final lexerAlien = LexerAlien();

    return Traductor(
      normalizador: Normalizador(ConversorNumerosEnLetras(numerosEs)),
      lexer: LexerEspanol(),
      corrector: Corrector(
        vocabulario,
        umbralCorto: reglas.entero('es', 'umbral_corto'),
        umbralLargo: reglas.entero('es', 'umbral_largo'),
        longitudLarga: reglas.entero('es', 'longitud_larga'),
      ),
      parser: ParserEspanol(diccionario, morfologia, reglas),
      generadorKethari: GeneradorKethari(lexico, reglas, numerosAlien),
      generadorOzh: GeneradorOzh(lexico, reglas, numerosAlien),
      validadorKethari: ValidadorKethari(lexico, reglas, lexerAlien),
      validadorOzh: ValidadorOzh(lexico, reglas, lexerAlien),
      preguntas: preguntas,
    );
  }

  CargadorArchivos cargador() => CargadorArchivos(senales, lexico, reglas);
}
