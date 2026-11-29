-- Esquema de la base de datos del traductor Axios (SQLite).
-- La orden "iniciar" lo ejecuta completo: BORRA y vuelve a crear todo.

DROP TABLE IF EXISTS lexico;
DROP TABLE IF EXISTS reglas;
DROP TABLE IF EXISTS cifras;
DROP TABLE IF EXISTS vocabulario_es;
DROP TABLE IF EXISTS numeros_es;
DROP TABLE IF EXISTS terminaciones_es;
DROP TABLE IF EXISTS irregulares_es;
DROP TABLE IF EXISTS senales;
DROP TABLE IF EXISTS preguntas;
DROP TABLE IF EXISTS cargas;

-- Lenguas alienígenas (versionadas) 

-- Léxico de Kethari y Ozh. Una corrección cierra la fila anterior
-- (vigente_hasta) e inserta una nueva: nunca se borra historia.
CREATE TABLE lexico (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  concepto       TEXT NOT NULL,
  lengua         TEXT NOT NULL CHECK (lengua IN ('kethari', 'ozh')),
  forma          TEXT NOT NULL,
  categoria      TEXT NOT NULL,
  fuente         TEXT NOT NULL,
  vigente_desde  TEXT NOT NULL,
  vigente_hasta  TEXT
);
CREATE INDEX idx_lexico_concepto ON lexico (concepto, lengua);
CREATE INDEX idx_lexico_forma    ON lexico (forma, lengua);

-- Reglas gramaticales y decisiones de la bitácora (lengua: kethari, ozh, es).
CREATE TABLE reglas (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  lengua         TEXT NOT NULL,
  clave          TEXT NOT NULL,
  valor          TEXT NOT NULL,
  fuente         TEXT NOT NULL,
  vigente_desde  TEXT NOT NULL,
  vigente_hasta  TEXT
);

-- Palabras para cada cifra.
CREATE TABLE cifras (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  lengua         TEXT NOT NULL,
  digito         INTEGER NOT NULL,
  forma          TEXT NOT NULL,
  fuente         TEXT NOT NULL,
  vigente_desde  TEXT NOT NULL,
  vigente_hasta  TEXT
);

-- Español 

CREATE TABLE vocabulario_es (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  forma      TEXT NOT NULL,
  lema       TEXT NOT NULL,
  categoria  TEXT NOT NULL,
  rasgos     TEXT NOT NULL DEFAULT ''
);
CREATE INDEX idx_vocabulario_forma ON vocabulario_es (forma);

CREATE TABLE numeros_es (
  palabra  TEXT PRIMARY KEY,
  valor    INTEGER NOT NULL,
  tipo     TEXT NOT NULL CHECK (tipo IN ('unidad', 'multiplicador', 'conector'))
);

CREATE TABLE terminaciones_es (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  clase        TEXT NOT NULL,
  terminacion  TEXT NOT NULL,
  base         TEXT NOT NULL CHECK (base IN ('raiz', 'infinitivo')),
  persona      INTEGER NOT NULL,
  numero       TEXT NOT NULL CHECK (numero IN ('sg', 'pl')),
  tiempo       TEXT NOT NULL CHECK (tiempo IN ('pasado', 'presente', 'futuro'))
);

CREATE TABLE irregulares_es (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  forma       TEXT NOT NULL,
  infinitivo  TEXT NOT NULL,
  persona     INTEGER NOT NULL,
  numero      TEXT NOT NULL,
  tiempo      TEXT NOT NULL
);

-- Registro de actividad 

CREATE TABLE senales (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  dia            INTEGER NOT NULL,
  voz            TEXT NOT NULL,
  transcripcion  TEXT NOT NULL,
  salida         TEXT NOT NULL,
  archivo        TEXT NOT NULL,
  fecha_carga    TEXT NOT NULL
);

CREATE TABLE preguntas (
  id                  INTEGER PRIMARY KEY AUTOINCREMENT,
  fecha               TEXT NOT NULL,
  texto_original      TEXT NOT NULL,
  texto_normalizado   TEXT,
  correcciones        TEXT,
  arbol               TEXT,
  kethari             TEXT,
  ozh                 TEXT,
  validacion_kethari  TEXT,
  validacion_ozh      TEXT,
  estado              TEXT NOT NULL,
  motivo              TEXT
);

CREATE TABLE cargas (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  archivo       TEXT NOT NULL,
  fecha         TEXT NOT NULL,
  lineas_ok     INTEGER NOT NULL,
  lineas_error  INTEGER NOT NULL
);
