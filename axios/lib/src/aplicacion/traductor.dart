import '../alien/generador_kethari.dart';
import '../alien/generador_ozh.dart';
import '../alien/validador_kethari.dart';
import '../alien/validador_ozh.dart';
import '../datos/repositorio_preguntas.dart';
import '../espanol/corrector.dart';
import '../espanol/lexer_espanol.dart';
import '../espanol/normalizador.dart';
import '../espanol/parser_espanol.dart';
import '../modelos/errores.dart';
import '../modelos/resultados.dart';

/// Orquestador: encadena las 8 fases y garantiza las 3 condiciones de Axios.
///
///  1. Ninguna pregunta se pierde → se registra ANTES de procesar y siempre
///     se completa (aprobada, rechazada o error interno).
///  2. No se transmite nada que no se pueda volver a leer → validadores.
///  3. No se inventa nada → los generadores fallan si falta respaldo.
class Traductor {
  final Normalizador normalizador;
  final LexerEspanol lexer;
  final Corrector corrector;
  final ParserEspanol parser;
  final GeneradorKethari generadorKethari;
  final GeneradorOzh generadorOzh;
  final ValidadorKethari validadorKethari;
  final ValidadorOzh validadorOzh;
  final RepositorioPreguntas preguntas;

  Traductor({
    required this.normalizador,
    required this.lexer,
    required this.corrector,
    required this.parser,
    required this.generadorKethari,
    required this.generadorOzh,
    required this.validadorKethari,
    required this.validadorOzh,
    required this.preguntas,
  });

  ResultadoTraduccion traducir(String entrada, {DateTime? fecha}) {
    final ahora = fecha ?? DateTime.now();
    final traza = Traza();
    final id = preguntas.registrar(entrada, ahora); // condición 1

    var correcciones = <Correccion>[];
    String? normalizado, arbol, kethari, ozh;

    try {
      final norm = normalizador.normalizar(entrada);
      normalizado = norm.texto;
      traza.anotar('1. Normalizador', norm.texto);

      final tokens = lexer.analizar(norm.texto);
      traza.anotar('2. Analizador léxico (AFD)', tokens.join('  '));

      final corregido = corrector.corregir(tokens);
      correcciones = corregido.correcciones;
      traza.anotar('3. Corrector',
          correcciones.isEmpty ? 'sin cambios' : correcciones.join('; '));
      if (corregido.desconocidas.isNotEmpty) {
        final lista = corregido.desconocidas
            .map((t) => '"${t.lexema}" (posición ${t.posicion})')
            .join(', ');
        throw ErrorTraduccion('corrector',
            'No hay respaldo para $lista. No se traduce nada que no se entienda.');
      }

      final oracion = parser.analizar(corregido.tokens, norm, traza: traza);
      arbol = oracion.describir();
      traza.anotar('6. Representación intermedia', arbol);

      kethari = generadorKethari.generar(oracion, ahora);
      traza.anotar('7a. Generador Kethari', kethari);
      ozh = generadorOzh.generar(oracion, ahora);
      traza.anotar('7b. Generador Ozh', ozh);

      final vk = validadorKethari.validar(kethari, ahora); // condición 2
      final vo = validadorOzh.validar(ozh, ahora);
      traza.anotar('8a. Validador Kethari', vk);
      traza.anotar('8b. Validador Ozh', vo);

      final aprobada = vk.valida && vo.valida;
      final motivo = aprobada
          ? null
          : 'El validador rechazó la traducción: ${[
              if (!vk.valida) 'Kethari → ${vk.detalle}',
              if (!vo.valida) 'Ozh → ${vo.detalle}',
            ].join(' | ')}';

      preguntas.completar(
        id,
        estado: aprobada ? 'aprobada' : 'rechazada_validador',
        normalizado: normalizado,
        correcciones: correcciones.join('; '),
        arbol: arbol,
        kethari: kethari,
        ozh: ozh,
        validacionKethari: '$vk',
        validacionOzh: '$vo',
        motivo: motivo,
      );
      return ResultadoTraduccion(
        idPregunta: id,
        aprobada: aprobada,
        kethari: aprobada ? kethari : null, // lo rechazado no se transmite
        ozh: aprobada ? ozh : null,
        motivo: motivo,
        correcciones: correcciones,
        traza: traza,
      );
    } on ErrorTraduccion catch (e) {
      traza.anotar('✗ Rechazo', e);
      preguntas.completar(id,
          estado: 'rechazada',
          normalizado: normalizado,
          correcciones: correcciones.join('; '),
          arbol: arbol,
          motivo: '$e');
      return ResultadoTraduccion(
          idPregunta: id,
          aprobada: false,
          motivo: '$e',
          correcciones: correcciones,
          traza: traza);
    } catch (e) {
      // Incluso un fallo inesperado queda registrado.
      preguntas.completar(id, estado: 'error_interno', motivo: '$e');
      return ResultadoTraduccion(
          idPregunta: id,
          aprobada: false,
          motivo: 'Error interno: $e',
          traza: traza);
    }
  }
}
