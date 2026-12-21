%{
import acciones.AS11;
import acciones.AS12;
import codigo.CodigoIntermedio;
import codigo.DatosFrom;
import codigo.ReduccionSimple;
import codigo.Operando;
import codigo.Terceto;
import errores.Errores;
import lexico.AnalizadorLexico;
import tablas.EntradaTS;

import java.util.ArrayList;
%}


/* Terminales */


%token ID          257
%token CTE_INT     258
%token CTE_FLOAT   259
%token CTE_STRING  260

%token IF          261
%token ELSE        262
%token END_IF      263
%token BEGIN_      264
%token END         265
%token POUT        266
%token RET         267
%token CLASS       268
%token FUNCTION    269
%token SHORTINT    270
%token SINGLEF     271

%token ASIG        272
%token MAYOR_IGUAL 273
%token MENOR_IGUAL 274
%token IGUAL       275
%token DISTINTO    276

%token FROM        277
%token TO          278
%token BY          279
%token REPEAT      280
%token AUTO        281
%token COMPTIME    282
%token EXTENDS     283
%token TOSF        284

%start programa

%%

/* Inicio del programa */

programa
    : nombre_programa bloque_declarativas BEGIN_ bloque_ejecutables END
        { estructura("Programa"); }
    ;

nombre_programa
    : ID
        { declararPrograma($1); }
    ;

/* Sentencias declarativas */

bloque_declarativas
    : /* vacio */
    | bloque_declarativas declarativa
    ;

declarativa
    : declaracion_variables
    | declaracion_comptime
    | declaracion_funcion
    | declaracion_auto_funcion
    | declaracion_clase
    | declaracion_objetos
    ;

tipo
    : SHORTINT    { $$ = new ParserVal(EntradaTS.TIPO_SHORTINT); }
    | SINGLEF     { $$ = new ParserVal(EntradaTS.TIPO_SINGLEF); }
    ;

declaracion_variables
    : tipo lista_variables ';'
        {
            estructura("Declaracion de variables");
            declararVariables($1.sval, $2, EntradaTS.USO_VARIABLE);
        }
    ;

/* Lista de variables */
lista_variables
    : ID                          { $$ = nuevaLista($1); }
    | lista_variables ',' ID      { $$ = agregarALista($1, $3); }
    ;

/* Declaracion comptime */
declaracion_comptime
    : COMPTIME tipo lista_variables ';'
        {
            estructura("Declaracion comptime");
            declararVariables($2.sval, $3, EntradaTS.USO_VARIABLE_COMPTIME);
        }
    ;

/* Declaracion de funciones */
/* La sintaxis del enunciado cierra con END y su ejemplo con END; asi que se aceptan las dos */
declaracion_funcion
    : encabezado_funcion bloque_declarativas BEGIN_ bloque_ejecutables END
        { cerrarFuncion(); }
    | encabezado_funcion bloque_declarativas BEGIN_ bloque_ejecutables END ';'
        { cerrarFuncion(); }
    ;

encabezado_funcion
    : tipo FUNCTION ID '(' parametros_formales ')'
        {
            estructura("Declaracion de funcion");
            abrirFuncion($3, $1.sval, EntradaTS.USO_FUNCION, $5);
        }
    ;

/* Parametros */
parametros_formales
    : parametro                             { $$ = nuevaLista($1); }
    | parametros_formales ',' parametro     { $$ = agregarALista($1, $3); }
    ;

/* El parametro queda como el valor del ID, con su tipo en sval */
parametro
    : tipo ID
        { $$ = $2; $$.sval = $1.sval; }
    ;

/* Declaracion de funcion auto */
declaracion_auto_funcion
    : encabezado_auto_funcion BEGIN_ bloque_ejecutables END ';'
        { cerrarAutoFuncion(); cerrarFuncion(); }
    ;

encabezado_auto_funcion
    : AUTO FUNCTION ID '(' parametros_formales ')'
        {
            abrirFuncion($3, "", EntradaTS.USO_FUNCION_AUTO, $5);
            abrirAutoFuncion();
        }
    ;

/* Clases y objetos */

declaracion_clase
    : encabezado_clase BEGIN_ cuerpo_clase END ';'
        { cerrarClase(); }
    ;

encabezado_clase
    : CLASS ID ID
        {
            estructura("Declaracion de clase");
            abrirClase($2, $3);
        }
    ;

cuerpo_clase
    : /* vacio */
    | cuerpo_clase miembro_clase
    ;

/* Los atributos son declaraciones de variables comunes. */
miembro_clase
    : declaracion_variables
    | declaracion_metodo
    | sentencia_extends
    ;

/* Metodos */
declaracion_metodo
    : encabezado_metodo BEGIN_ bloque_ejecutables END ';'
        { cerrarFuncion(); }
    ;

encabezado_metodo
    : tipo ID '(' parametros_formales ')'
        {
            estructura("Declaracion de metodo");
            abrirFuncion($2, $1.sval, EntradaTS.USO_METODO, $4);
        }
    ;

/* Herencia multiple */
sentencia_extends
    : EXTENDS lista_nombres_clase ';'
        {
            estructura("Sentencia EXTENDS");
            agregarPadres($2);
        }
    ;

lista_nombres_clase
    : ID                              { $$ = nuevaLista(usarClase($1)); }
    | lista_nombres_clase ',' ID      { $$ = agregarALista($1, usarClase($3)); }
    ;

/* ca a1, a2;   El primer ID es el nombre de la clase. */
declaracion_objetos
    : ID lista_objetos ';'
        {
            estructura("Declaracion de objetos");
            declararObjetos($1, $2);
        }
    ;

lista_objetos
    : ID                          { $$ = nuevaLista($1); }
    | lista_objetos ',' ID        { $$ = agregarALista($1, $3); }
    ;

/* Ejecutables */

bloque_ejecutables
    : /* vacio */
    | bloque_ejecutables ejecutable
    ;

ejecutable
    : asignacion
    | sentencia_if
    | sentencia_pout
    | sentencia_ret
    | sentencia_from
    ;

/* Asignacion */
asignacion
    : destino ASIG expresion ';'
        {
            estructura("Asignacion");
            asignar($1, $3, $2.ival);
        }
    ;

/* Destino: variable o atributo de objeto. En dval queda el numero del proximo terceto,
   para sacar lo que genere la expresion si el destino es comptime (tema 22) */
destino
    : ID                { $$ = operandoDe(usarVariableUObjeto($1)); $$.dval = codigo.proximoNumero(); }
    | acceso_atributo
    ;

/* Bloque de sentencias: simple o compuesto */
bloque
    : ejecutable
    | BEGIN_ bloque_ejecutables END
    ;

/* Sentencia condicional IF-ELSE (END_IF evita else colgante) */
sentencia_if
    : encabezado_if bloque END_IF ';'
        { cerrarIf($1, null); }
    | encabezado_if bloque inicio_else bloque END_IF ';'
        { cerrarIf($1, $3); }
    ;

/* El encabezado deja en ival el numero de su BF (-1 si la condicion vino con error) */
encabezado_if
    : IF '(' condicion ')'
        {
            estructura("Sentencia IF");
            controlesAbiertos++;
            $$ = new ParserVal(generarBF($3));
        }
    ;

/* Al leer el else se genera el BI que saltea su bloque; deja en ival el numero del BI */
inicio_else
    : ELSE
        { $$ = new ParserVal(codigo.agregar(new Terceto("BI", null, null, ""))); }
    ;

condicion
    : expresion comparador expresion
        { $$ = comparar($2.sval, $1, $3, $2.ival); }
    ;

/* El comparador lleva su texto en sval, para el terceto */
comparador
    : '<'             { $$.sval = "<"; }
    | '>'             { $$.sval = ">"; }
    | MENOR_IGUAL     { $$.sval = "<="; }
    | MAYOR_IGUAL     { $$.sval = ">="; }
    | IGUAL           { $$.sval = "=="; }
    | DISTINTO        { $$.sval = "!="; }
    ;

/* Salida por pantalla: una cadena o una expresion. */
sentencia_pout
    : POUT '(' CTE_STRING ')' ';'
        {
            estructura("Sentencia POUT");
            generarPout(operandoDe($3), $1.ival);
        }
    | POUT '(' expresion ')' ';'
        {
            estructura("Sentencia POUT");
            generarPout($3, $1.ival);
        }
    ;

/* Sentencia de retorno (registra presencia de ret) */
sentencia_ret
    : RET '(' expresion ')' ';'
        {
            estructura("Retorno");
            registrarRet();
            generarRet($3, $1.ival);
        }
    ;


/* Bucle FROM */
sentencia_from
    : encabezado_from bloque_from
        { cerrarFrom($1); }
    ;

bloque_from
    : ejecutable
    | BEGIN_ bloque_ejecutables END ';'
    ;

encabezado_from
    : FROM ID ASIG constante TO constante BY constante REPEAT
        {
            estructura("Sentencia FROM");
            controlesAbiertos++;
            $$ = abrirFrom($2, $4, $6, $8, $1.ival);
        }
    ;

/* Expresiones aritmeticas */
expresion
    : expresion '+' termino     { $$ = operar("+", $1, $3, $2.ival); }
    | expresion '-' termino     { $$ = operar("-", $1, $3, $2.ival); }
    | termino
    ;

termino
    : termino '*' factor        { $$ = operar("*", $1, $3, $2.ival); }
    | termino '/' factor        { $$ = operar("/", $1, $3, $2.ival); }
    | factor
    ;

/* Operandos de expresion */
/* Cada factor deja en su valor el Operando que lo representa */
factor
    : ID                        { $$ = operandoDe(valorComptime(usarVariableUObjeto($1))); }
    | constante                 { $$ = operandoDe($1); }
    | invocacion_funcion
    | conversion
    | asignacion_en_expresion
    | acceso_atributo
    | invocacion_metodo
    ;

/* Acceso a atributos (tema 29): deja el Operando [n] del terceto ([], obj, indice) */
acceso_atributo
    : ID '[' indice ']'
        {
            estructura("Acceso a atributo");
            $$ = accederAtributo(usarObjeto($1), $3, $1.ival);
        }
    ;

indice
    : ID            { $$ = valorComptime(usarVariable($1)); }
    | constante
    ;

/* Constantes numericas */
constante
    : CTE_INT
        { controlarEnteroPositivo($1); }
    | '-' CTE_INT
        { $$ = negarEntero($2); }
    | CTE_FLOAT
    | '-' CTE_FLOAT
        { $$ = negarFlotante($2); }
    ;

/* Asignacion en expresion */
asignacion_en_expresion
    : encabezado_asignacion_en_expresion expresion ')'
        {
            enAsignacionExpresion = false;
            estructura("Asignacion en expresion");
            $$ = asignar($1, $2, $1.ival);
        }
    ;

/* Control de no anidamiento en asignaciones dentro de expresiones */
encabezado_asignacion_en_expresion
    : ID '=' '('
        {
            $$ = operandoDe(usarVariableUObjeto($1));
            $$.dval = codigo.proximoNumero();
            if (enAsignacionExpresion) {
                errorSintactico(lexico.getLineaActual(),
                        "no se permite anidamiento de asignaciones en expresiones.");
            }
            enAsignacionExpresion = true;
        }
    ;

/* Conversion explicita tosf */
conversion
    : TOSF '(' expresion ')'
        {
            estructura("Conversion tosf");
            $$ = convertir($3, $1.ival);
        }
    ;

invocacion_funcion
    : ID '(' parametros_reales ')'
        {
            estructura("Invocacion a funcion");
            $$ = invocar(usarFuncion($1), $3, $1.ival);
        }
    ;

/* Invocacion a metodo */
invocacion_metodo
    : ID '.' ID '(' parametros_reales ')'
        {
            estructura("Invocacion a metodo");
            $$ = invocarMetodo(usarObjeto($1), $3, $5, $1.ival);
        }
    ;

parametros_reales
    : parametro_real                            { $$ = nuevaLista($1); }
    | parametros_reales ',' parametro_real      { $$ = agregarALista($1, $3); }
    ;

/* Parametro real (expresion general) */
parametro_real
    : expresion
    ;

/* Recuperacion de errores */

/* Sincronizacion general hasta el delimitador ';' */
ejecutable
    : error ';'
        { errorSintactico("sentencia ejecutable invalida; se descarta hasta el ';'."); yyerrok(); }
    ;

declarativa
    : error ';'
        { errorSintactico("declaracion invalida; se descarta hasta el ';'."); yyerrok(); }
    ;

miembro_clase
    : error ';'
        { errorSintactico("miembro de clase invalido; se descarta hasta el ';'."); yyerrok(); }
    ;

/* Deteccion de falta de ';' al final de sentencias */
asignacion
    : destino ASIG expresion error ';'
        { errorSintactico(describirErrorExpresion("la expresion de la asignacion")); yyerrok(); }
    | destino ASIG expresion error
        {
            errorFaltaPuntoYComa("la asignacion");
            asignar($1, $3, $2.ival);
        }
    ;
declaracion_variables
    : tipo lista_variables error
        {
            errorFaltaPuntoYComa("la declaracion de variables");
            declararVariables($1.sval, $2, EntradaTS.USO_VARIABLE);
        }
    ;
declaracion_comptime
    : COMPTIME tipo lista_variables error
        {
            errorFaltaPuntoYComa("la declaracion comptime");
            declararVariables($2.sval, $3, EntradaTS.USO_VARIABLE_COMPTIME);
        }
    ;
declaracion_objetos
    : ID lista_objetos error
        {
            errorFaltaPuntoYComa("la declaracion de objetos");
            declararObjetos($1, $2);
        }
    ;
sentencia_pout
    : POUT '(' CTE_STRING ')' error         { errorFaltaPuntoYComa("la sentencia pout"); generarPout(operandoDe($3), $1.ival); }
    | POUT '(' expresion ')' error          { errorFaltaPuntoYComa("la sentencia pout"); generarPout($3, $1.ival); }
    ;
sentencia_ret
    : RET '(' expresion ')' error
        {
            errorFaltaPuntoYComa("la sentencia ret");
            registrarRet();
            generarRet($3, $1.ival);
        }
    ;
sentencia_extends
    : EXTENDS lista_nombres_clase error     { errorFaltaPuntoYComa("la sentencia extends"); agregarPadres($2); }
    ;
sentencia_if
    : encabezado_if bloque END_IF error                 { errorFaltaPuntoYComa("la sentencia if"); cerrarIf($1, null); }
    | encabezado_if bloque inicio_else bloque END_IF error
        { errorFaltaPuntoYComa("la sentencia if"); cerrarIf($1, $3); }
    ;

/* Errores en la condicion del IF (parentesis faltantes o expresion invalida) */
encabezado_if
    : IF '(' error ')'
        {
            errorSintactico(describirErrorExpresion("la condicion del if"));
            yyerrok();
            estructura("Sentencia IF");
            controlesAbiertos++;
            $$ = new ParserVal(-1);
        }
    | IF '(' error
        {
            errorSintactico(faltaCierreOCondicionInvalida());
            yyerrok();
            estructura("Sentencia IF");
            controlesAbiertos++;
            $$ = new ParserVal(-1);
        }
    | IF condicion ')'
        {
            errorSintactico("falta el '(' que abre la condicion del if.");
            estructura("Sentencia IF");
            controlesAbiertos++;
            $$ = new ParserVal(generarBF($2));
        }
    | IF error
        {
            errorSintactico("faltan los parentesis de la condicion del if.");
            yyerrok();
            estructura("Sentencia IF");
            controlesAbiertos++;
            $$ = new ParserVal(-1);
        }
    ;

/* Falta de delimitador end_if */
sentencia_if
    : encabezado_if bloque error
        { errorSintactico("falta end_if."); yyerrok(); cerrarIf($1, null); }
    | encabezado_if bloque inicio_else bloque error
        { errorSintactico("falta end_if."); yyerrok(); cerrarIf($1, $3); }
    ;

/* Encabezado del bucle FROM incompleto */
encabezado_from
    : FROM error REPEAT
        { errorSintactico("falta algun elemento en el encabezado del from (id, ':=', to, by o constantes)."); yyerrok(); estructura("Sentencia FROM"); controlesAbiertos++; }
    ;

/* Falta de cuerpo en la iteracion. */
sentencia_from
    : encabezado_from ';'
        {
            errorSintactico("falta el cuerpo del from despues de repeat.");
            cerrarFrom($1);
        }
    ;

/* Operador ':=' invalido en expresion (corresponde '=') */
encabezado_asignacion_en_expresion
    : ID ASIG '('
        {
            errorSintactico("en una asignacion dentro de una expresion va '=', no ':='.");
            enAsignacionExpresion = true;
            $$ = operandoDe(usarVariableUObjeto($1));
            $$.dval = codigo.proximoNumero();
        }
    ;

/* Asignacion con '=' en lugar de ':=' */
asignacion
    : destino '=' expresion ';'
        {
            errorSintactico("la asignacion se escribe con ':=', no con '='.");
            asignar($1, $3, $2.ival);
        }
    ;

/* Declaracion comptime sin tipo */
declaracion_comptime
    : COMPTIME lista_variables ';'
        {
            errorSintactico("falta el tipo en la declaracion comptime.");
            declararVariables("", $2, EntradaTS.USO_VARIABLE_COMPTIME);
        }
    ;

/* Declaracion de clase sin codigo de estructura */
encabezado_clase
    : CLASS ID
        {
            errorSintactico("falta el codigo en la declaracion de la clase.");
            estructura("Declaracion de clase");
            abrirClase($2, null);
        }
    ;

/* Extends sin lista de clases */
sentencia_extends
    : EXTENDS ';'
        { errorSintactico("falta el nombre o la lista de clases despues de extends."); }
    ;

/* Sentencia pout sin argumento */
sentencia_pout
    : POUT '(' ')' ';'
        { errorSintactico("falta el argumento de la sentencia pout."); }
    ;

/* Falta de ';' tras bloque END */
declaracion_auto_funcion
    : encabezado_auto_funcion BEGIN_ bloque_ejecutables END error
        { errorFaltaPuntoYComa("la funcion auto"); cerrarAutoFuncion(); cerrarFuncion(); }
    ;
declaracion_clase
    : encabezado_clase BEGIN_ cuerpo_clase END error    { errorFaltaPuntoYComa("la declaracion de clase"); cerrarClase(); }
    ;
declaracion_metodo
    : encabezado_metodo BEGIN_ bloque_ejecutables END error    { errorFaltaPuntoYComa("la declaracion del metodo"); cerrarFuncion(); }
    ;
bloque_from
    : BEGIN_ bloque_ejecutables END error    { errorFaltaPuntoYComa("la sentencia from"); }
    ;

/* Error de sintaxis en la expresion de una asignacion */
asignacion
    : destino ASIG error ';'
        { errorSintactico(describirErrorExpresion("la expresion de la asignacion")); yyerrok(); }
    | destino ASIG error
        { errorFaltaPuntoYComa("la asignacion"); }
    ;


/* Falta de operador entre operandos */
termino
    : termino CTE_INT      { errorSintactico("falta un operador entre dos operandos."); }
    | termino CTE_FLOAT    { errorSintactico("falta un operador entre dos operandos."); }
    | termino conversion   { errorSintactico("falta un operador entre dos operandos."); }
    ;

/* Falta de nombre del programa */
nombre_programa
    : error    { errorSintactico("falta el nombre del programa."); yyerrok(); }
    ;

/* Falta de END de cierre del programa */
programa
    : nombre_programa bloque_declarativas BEGIN_ bloque_ejecutables
        { errorSintactico("falta el end que cierra el programa."); estructura("Programa"); }
    ;

/* Errores en declaraciones de funciones y metodos */
encabezado_funcion
    : tipo FUNCTION '(' parametros_formales ')'
        {
            errorSintactico("falta el nombre de la funcion.");
            estructura("Declaracion de funcion");
            abrirFuncion(null, $1.sval, EntradaTS.USO_FUNCION, $4);
        }
    | tipo FUNCTION ID '(' ')'
        {
            errorSintactico("la funcion debe tener al menos un parametro.");
            estructura("Declaracion de funcion");
            abrirFuncion($3, $1.sval, EntradaTS.USO_FUNCION, null);
        }
    ;
encabezado_auto_funcion
    : AUTO FUNCTION '(' parametros_formales ')'
        {
            errorSintactico("falta el nombre de la funcion auto.");
            abrirFuncion(null, "", EntradaTS.USO_FUNCION_AUTO, $4);
            abrirAutoFuncion();
        }
    | AUTO FUNCTION ID '(' ')'
        {
            errorSintactico("la funcion auto debe tener al menos un parametro.");
            abrirFuncion($3, "", EntradaTS.USO_FUNCION_AUTO, null);
            abrirAutoFuncion();
        }
    ;
encabezado_metodo
    : tipo ID '(' ')'
        {
            errorSintactico("el metodo debe tener al menos un parametro.");
            estructura("Declaracion de metodo");
            abrirFuncion($2, $1.sval, EntradaTS.USO_METODO, null);
        }
    ;

/* Parametro formal sin nombre o sin tipo */
parametro
    : tipo    { errorSintactico("falta el nombre del parametro formal."); }
    | ID      { errorSintactico("falta el tipo del parametro formal."); $$.sval = ""; }
    ;

/* Falta de ',' entre variables */
lista_variables
    : lista_variables ID
        {
            errorSintactico("falta ',' entre las variables de la declaracion.");
            $$ = agregarALista($1, $2);
        }
    ;

/* Falta de delimitador BEGIN principal */
programa
    : nombre_programa bloque_declarativas falta_begin bloque_ejecutables END
        { estructura("Programa"); }
    ;
falta_begin
    : error    { errorSintactico("falta el begin que abre las sentencias ejecutables."); yyerrok(); }
    ;

/* Falta de ')' de cierre en parametros de metodo */
invocacion_metodo
    : ID '.' ID '(' error
        {
            errorSintactico("falta el ')' que cierra los parametros del metodo.");
            yyerrok();
            estructura("Invocacion a metodo");
            usarObjeto($1);
            $$ = operandoConError();
        }
    ;

%%

/* Codigo java */

private AnalizadorLexico lexico;

private ArrayList<String> tokens = new ArrayList<>();
private ArrayList<String> estructuras = new ArrayList<>();

/* Flag de presencia de ret en auto function */
private boolean autoFuncionTieneRet = false;
private int lineaAutoFuncion = 0;

/* Tema 21: tipos de los ret de la auto function que se esta leyendo */
private boolean autoDevuelveShortint = false;
private boolean autoDevuelveSinglef = false;

/* Funciones, auto functions y metodos abiertos: el ultimo es donde estamos (para los ret) */
private ArrayList<EntradaTS> funciones = new ArrayList<>();

/* Flag de control de no anidamiento en asignaciones dentro de expresiones */
private boolean enAsignacionExpresion = false;

/* Cantidad de if y from abiertos: adentro no se puede asignar una variable comptime (tema 22) */
private int controlesAbiertos = 0;

/* Ambito actual para el name mangling (a:prueba:f). Si falta el nombre del programa queda main */
private String ambitoActual = "main";
private int ambitosProvisorios = 0;

/* Clase cuyo cuerpo se esta leyendo: sus declaraciones de variables son atributos */
private EntradaTS claseActual = null;
private String ambitoClaseActual = "";
private int lineaClaseActual = 0;

/* Clases declaradas, para comparar las que tienen el mismo codigo (tema 24) */
private ArrayList<EntradaTS> clases = new ArrayList<>();

/* Codigo intermedio: una lista de tercetos por funcion y metodo, mas la del programa */
private CodigoIntermedio codigo = new CodigoIntermedio();

/* Control y seguimiento de lineas para recuperacion de errores */
private int lineaTokenActual = 1;
private int lineaTokenAnterior = 1;
private boolean hayErrorPendiente = false;
private int lineaErrorPendiente = 0;
private String mensajeErrorPendiente = "";
private int lineaAnteriorPendiente = 0;
private int tokenActual = 0;
private int tokenAnterior = 0;
private int tokenAnteriorPendiente = 0;

public Parser(AnalizadorLexico lexico) {
    this.lexico = lexico;
}

public CodigoIntermedio getCodigo() {
    return codigo;
}

/* Obtiene el siguiente token desde el analizador lexico */
int yylex() {
    lineaTokenAnterior = lineaTokenActual;
    tokenAnterior = tokenActual;
    int codigo = lexico.yylex();
    tokenActual = codigo;
    yylval = lexico.yylval;
    lineaTokenActual = lexico.getLineaActual();
    yylval.ival = lineaTokenActual;     // los errores semanticos usan la linea del token, no la del lookahead

    if (codigo != 0) {
        tokens.add(lexico.getUltimoToken().toString());
    }

    return codigo;
}

/* Manejador de error sintactico de Yacc: retiene el evento para desambiguar el mensaje */
void yyerror(String mensaje) {
    descargarErrorPendiente();

    if (mensaje.toLowerCase().contains("underflow")) {
        errorSintactico(lineaTokenActual, "no se pudo recuperar del error; se abandona el analisis.");
        return;
    }

    hayErrorPendiente = true;
    lineaErrorPendiente = lineaTokenActual;
    lineaAnteriorPendiente = lineaTokenAnterior;
    tokenAnteriorPendiente = tokenAnterior;
    mensajeErrorPendiente = mensaje;
}

/* Registra error sintactico con descripcion especifica */
private void errorSintactico(String descripcion) {
    int linea = lineaTokenActual;
    if (hayErrorPendiente) {
        linea = lineaErrorPendiente;
        hayErrorPendiente = false;
    }
    errorSintactico(linea, descripcion);
}

private void errorSintactico(int linea, String descripcion) {
    lexico.getErrores().agregar(linea, Errores.SINTACTICO, descripcion);
}

/* Reporta la falta de ';' en la linea del token previo */
private void errorFaltaPuntoYComa(String donde) {
    int linea = lineaTokenAnterior;
    if (hayErrorPendiente) {
        linea = lineaAnteriorPendiente;
        hayErrorPendiente = false;
    }
    errorSintactico(linea, "falta ';' al final de " + donde + ".");
    yyerrok();
}

/* Determina el diagnostico de error en expresion segun el token previo */
private String describirErrorExpresion(String donde) {
    int t = tokenAnteriorPendiente;
    if (t == '+' || t == '-' || t == '*' || t == '/') {
        return "falta el operando despues de '" + (char) t + "'.";
    }
    if (t == ASIG) {
        return "falta la expresion despues de ':='.";
    }
    return donde + " es invalida.";
}

/* Diagnostico para cierre de condicion en sentencia IF */
private String faltaCierreOCondicionInvalida() {
    int t = tokenAnteriorPendiente;
    if (t == ID || t == CTE_INT || t == CTE_FLOAT || t == ')' || t == ']') {
        return "falta el ')' que cierra la condicion del if.";
    }
    return "la condicion del if es invalida.";
}

/* Emite el error pendiente si no fue consumido por una regla especifica */
private void descargarErrorPendiente() {
    if (hayErrorPendiente) {
        hayErrorPendiente = false;
        errorSintactico(lineaErrorPendiente, "construccion invalida (" + mensajeErrorPendiente + ").");
    }
}

/* Restablece el estado del analizador tras una recuperacion de error */
private void yyerrok() {
    yyerrflag = 0;
    enAsignacionExpresion = false;
}

/* Finaliza el analisis y descarga errores pendientes si los hubiera */
public void terminarAnalisis() {
    descargarErrorPendiente();
    lexico.getTablaDeSimbolos().eliminarSinUso();
}

/* Registra una estructura sintactica reconocida con su numero de linea */
private void estructura(String descripcion) {
    estructuras.add("Linea " + lexico.getLineaActual() + ": " + descripcion);
}

/* Ambitos y declaraciones */

private void errorSemantico(int linea, String descripcion) {
    lexico.getErrores().agregar(linea, Errores.SEMANTICO, descripcion);
}

private String lexemaDe(ParserVal id) {
    return ((EntradaTS) id.obj).getLexema();
}

private void abrirAmbito(String nombre) {
    ambitoActual = ambitoActual + ":" + nombre;
}

private void cerrarAmbito() {
    int corte = ambitoActual.lastIndexOf(':');
    if (corte > 0) {
        ambitoActual = ambitoActual.substring(0, corte);
    }
}

/* Para una funcion o clase sin nombre o redeclarada: un ambito que no choque con ningun otro */
private String nombreProvisorio() {
    ambitosProvisorios++;
    return "sin_nombre#" + ambitosProvisorios;
}

/* Busca un nombre desde el ambito actual hacia afuera: nombre:prueba:f:g, nombre:prueba:f, nombre:prueba */
private EntradaTS buscar(String nombre) {
    String ambito = ambitoActual;
    EntradaTS entrada = buscarEnAmbito(nombre, ambito);
    while (entrada == null && ambito.contains(":")) {
        ambito = ambito.substring(0, ambito.lastIndexOf(':'));
        entrada = buscarEnAmbito(nombre, ambito);
    }
    return entrada;
}

/* En el ambito de la clase que se esta leyendo tambien cuenta lo heredado (tema 30) */
private EntradaTS buscarEnAmbito(String nombre, String ambito) {
    EntradaTS entrada = lexico.getTablaDeSimbolos().buscar(nombre + ":" + ambito);
    if (entrada == null && claseActual != null && ambito.equals(ambitoClaseActual)) {
        entrada = buscarEnPadres(claseActual, nombre);
    }
    return entrada;
}

/* Un atributo o metodo de la clase. Si no esta, se busca en sus padres en el orden del extends,
   y en cada padre se recorren sus propias padres antes de pasar a la siguiente */
private EntradaTS buscarEnClase(EntradaTS clase, String nombre) {
    EntradaTS miembro = lexico.getTablaDeSimbolos().buscar(nombre + ":" + ambitoDeClase(clase));
    if (miembro == null) {
        miembro = buscarEnPadres(clase, nombre);
    }
    return miembro;
}

private EntradaTS buscarEnPadres(EntradaTS clase, String nombre) {
    for (EntradaTS padre : clase.getPadres()) {
        EntradaTS miembro = buscarEnClase(padre, nombre);
        if (miembro != null) {
            return miembro;
        }
    }
    return null;
}

/* Borra la entrada que dejo el lexico para un identificador, si nadie le asigno un uso */
private void quitarEntradaDelLexico(String nombre) {
    EntradaTS entrada = lexico.getTablaDeSimbolos().buscar(nombre);
    if (entrada != null && entrada.getUso().isEmpty()) {
        lexico.getTablaDeSimbolos().eliminar(nombre);
    }
}

/* Registra el nombre en el ambito actual. Devuelve null si ya estaba declarado en este ambito */
private EntradaTS declarar(ParserVal id, String uso, String tipo) {
    String nombre = lexemaDe(id);
    quitarEntradaDelLexico(nombre);
    EntradaTS nueva = new EntradaTS(nombre + ":" + ambitoActual, tipo, uso, null);
    EntradaTS existente = lexico.getTablaDeSimbolos().buscarOInsertar(nueva.getLexema(), nueva);
    if (existente != nueva) {
        errorSemantico(id.ival, nombre + " ya fue declarada en este ambito como " + existente.getUso() + ".");
        return null;
    }
    return nueva;
}

private void declararPrograma(ParserVal id) {
    EntradaTS programa = (EntradaTS) id.obj;
    programa.setUso(EntradaTS.USO_PROGRAMA);
    ambitoActual = programa.getLexema();
    codigo.nombrarPrograma(programa.getLexema());
}

/* Variables y comptime. Adentro del cuerpo de una clase son atributos */
private void declararVariables(String tipo, ParserVal lista, String uso) {
    if (claseActual != null) {
        uso = EntradaTS.USO_ATRIBUTO;
    }
    for (ParserVal id : elementos(lista)) {
        EntradaTS variable = declarar(id, uso, tipo);
        if (variable != null && claseActual != null) {
            claseActual.getAtributos().add(variable);
        }
    }
}

/* Funciones, auto functions y metodos: se declaran, se abre su ambito y adentro van los parametros */
private void abrirFuncion(ParserVal id, String tipo, String uso, ParserVal parametros) {
    EntradaTS funcion = null;
    if (id != null) {
        funcion = declarar(id, uso, tipo);
    }
    String nombre;
    if (funcion != null) {
        nombre = lexemaDe(id);
    } else {
        nombre = nombreProvisorio();
    }
    EntradaTS entrada = funcion;
    if (entrada == null) {
        // sin nombre o redeclarada: igual hace falta su tipo para controlar los ret
        entrada = new EntradaTS(nombre, tipo, uso, null);
    }
    // la lista se titula con el nombre completo, por ejemplo FUNCION f:prueba
    codigo.abrirLista(uso.toUpperCase() + " " + nombre + ":" + ambitoActual, entrada);
    funciones.add(entrada);
    abrirAmbito(nombre);
    for (ParserVal parametro : elementos(parametros)) {
        // un parametro sin nombre no tiene nada que declarar
        if (parametro.obj != null) {
            EntradaTS declarado = declarar(parametro, EntradaTS.USO_PARAMETRO, parametro.sval);
            if (declarado != null && funcion != null) {
                funcion.getParametros().add(declarado);
            }
        }
    }
}

private void abrirClase(ParserVal id, ParserVal codigo) {
    EntradaTS clase = declarar(id, EntradaTS.USO_CLASE, "");
    lineaClaseActual = id.ival;
    if (clase != null) {
        abrirAmbito(lexemaDe(id));
        clases.add(clase);
    } else {
        // redeclarada: sus atributos se juntan en una entrada que no va a la tabla
        clase = new EntradaTS(lexemaDe(id), "", EntradaTS.USO_CLASE, null);
        abrirAmbito(nombreProvisorio());
    }
    ambitoClaseActual = ambitoActual;
    if (codigo != null) {
        clase.setCodigo(lexemaDe(codigo));
        quitarEntradaDelLexico(lexemaDe(codigo));
    }
    claseActual = clase;
}

/* Al terminar una funcion, auto function o metodo: se vuelve al ambito y a la lista de tercetos anteriores */
private void cerrarFuncion() {
    if (!funciones.isEmpty()) {
        EntradaTS funcion = funciones.remove(funciones.size() - 1);
        if (funcion.getUso().equals(EntradaTS.USO_FUNCION_AUTO)) {
            funcion.setTipo(tipoDeAutoFuncion());
        }
        generarRetornoPorDefecto(funcion.getTipo());
    }
    cerrarAmbito();
    codigo.cerrarLista();
}

/* Tema 30: extends cb, cc; cada nombre ya se controlo como clase visible. Una clase no hereda de si misma */
private void agregarPadres(ParserVal lista) {
    if (claseActual == null) {
        return;
    }
    for (ParserVal nombre : elementos(lista)) {
        if (!(nombre.obj instanceof EntradaTS)) {
            continue;
        }
        EntradaTS padre = (EntradaTS) nombre.obj;
        if (padre == claseActual) {
            errorSemantico(nombre.ival, "la clase " + nombreSinAmbito(padre) + " no puede heredar de si misma.");
        } else {
            claseActual.getPadres().add(padre);
        }
    }
}

private void cerrarClase() {
    if (claseActual != null) {
        controlarCodigo(claseActual);
    }
    cerrarAmbito();
    claseActual = null;
}

/* Tema 24: si otra clase ya tiene el mismo codigo, las dos tienen que tener los mismos atributos
   (cantidad, tipo y orden), contando los heredados. Los metodos no cuentan */
private void controlarCodigo(EntradaTS clase) {
    if (clase.getCodigo().isEmpty()) {
        return;
    }
    for (EntradaTS otra : clases) {
        if (otra != clase && otra.getCodigo().equals(clase.getCodigo())) {
            if (!mismaEstructura(otra, clase)) {
                errorSemantico(lineaClaseActual, "las clases " + nombreSinAmbito(otra) + " y " + nombreSinAmbito(clase)
                        + " tienen el mismo codigo y distinta estructura.");
            }
            return;
        }
    }
}

private boolean mismaEstructura(EntradaTS a, EntradaTS b) {
    ArrayList<EntradaTS> atributosA = a.posiciones();
    ArrayList<EntradaTS> atributosB = b.posiciones();
    if (atributosA.size() != atributosB.size()) {
        return false;
    }
    for (int i = 0; i < atributosA.size(); i++) {
        if (!atributosA.get(i).getTipo().equals(atributosB.get(i).getTipo())) {
            return false;
        }
    }
    return true;
}

/* ca a1, a2; : el tipo de cada objeto es la clase, con su nombre completo (ca:prueba) */
private void declararObjetos(ParserVal idClase, ParserVal lista) {
    EntradaTS clase = (EntradaTS) usarClase(idClase).obj;
    String tipo = "";
    if (clase != null) {
        tipo = clase.getLexema();
    }
    for (ParserVal id : elementos(lista)) {
        declarar(id, EntradaTS.USO_OBJETO, tipo);
    }
}

/* Uso de identificadores: cada lugar acepta ciertos usos */

private ParserVal usarVariable(ParserVal id) {
    return usar(id, new String[] { EntradaTS.USO_VARIABLE, EntradaTS.USO_VARIABLE_COMPTIME,
            EntradaTS.USO_PARAMETRO, EntradaTS.USO_ATRIBUTO },
            "la variable " + lexemaDe(id) + " no fue declarada.", "como variable");
}

/* Una variable o un objeto: los objetos se pueden asignar entre si (tema 24) */
private ParserVal usarVariableUObjeto(ParserVal id) {
    return usar(id, new String[] { EntradaTS.USO_VARIABLE, EntradaTS.USO_VARIABLE_COMPTIME,
            EntradaTS.USO_PARAMETRO, EntradaTS.USO_ATRIBUTO, EntradaTS.USO_OBJETO },
            "la variable " + lexemaDe(id) + " no fue declarada.", "como variable");
}

private ParserVal usarFuncion(ParserVal id) {
    return usar(id, new String[] { EntradaTS.USO_FUNCION, EntradaTS.USO_FUNCION_AUTO },
            "la funcion " + lexemaDe(id) + " no fue declarada.", "como funcion");
}

private ParserVal usarObjeto(ParserVal id) {
    return usar(id, new String[] { EntradaTS.USO_OBJETO },
            "el objeto " + lexemaDe(id) + " no fue declarado.", "como objeto");
}

private ParserVal usarControlFrom(ParserVal id) {
    return usar(id, new String[] { EntradaTS.USO_VARIABLE, EntradaTS.USO_PARAMETRO },
            "la variable " + lexemaDe(id) + " no fue declarada.", "como variable de control del from");
}

private ParserVal usarClase(ParserVal id) {
    return usar(id, new String[] { EntradaTS.USO_CLASE },
            "la clase " + lexemaDe(id) + " no fue declarada.", "como clase");
}

/* Busca el simbolo, controla que su uso sirva en ese lugar y lo devuelve en un ParserVal con la linea del token.
   Si hay error, el ParserVal queda sin simbolo (obj en null). */
private ParserVal usar(ParserVal id, String[] usosValidos, String siNoExiste, String comoSeUsa) {
    String nombre = lexemaDe(id);
    quitarEntradaDelLexico(nombre);
    EntradaTS simbolo = buscar(nombre);
    if (simbolo == null) {
        errorSemantico(id.ival, siNoExiste);
    } else if (!usoValido(simbolo.getUso(), usosValidos)) {
        errorSemantico(id.ival, nombre + " es " + conArticulo(simbolo.getUso())
                + " y no se puede usar " + comoSeUsa + ".");
        simbolo = null;
    }
    ParserVal valor = new ParserVal(simbolo);
    valor.ival = id.ival;
    return valor;
}

private boolean usoValido(String uso, String[] usosValidos) {
    for (String valido : usosValidos) {
        if (uso.equals(valido)) {
            return true;
        }
    }
    return false;
}

/* "una funcion", "un parametro"... para armar el mensaje de uso incorrecto */
private String conArticulo(String uso) {
    if (uso.startsWith("variable") || uso.startsWith("funcion") || uso.equals(EntradaTS.USO_CLASE)) {
        return "una " + uso;
    }
    return "un " + uso;
}

/* Expresiones y tercetos. El valor de cada expresion es un Operando: un simbolo o [n] */

/* Una variable, parametro o constante como operando. Si no hay simbolo o no tiene tipo, el operando trae error */
private ParserVal operandoDe(ParserVal simbolo) {
    ParserVal valor;
    if (simbolo == null || !(simbolo.obj instanceof EntradaTS) || ((EntradaTS) simbolo.obj).getTipo().isEmpty()) {
        valor = new ParserVal(Operando.conError());
    } else {
        valor = new ParserVal(new Operando((EntradaTS) simbolo.obj));
    }
    if (simbolo != null) {
        valor.ival = simbolo.ival;
    }
    return valor;
}

private ParserVal operandoConError() {
    return new ParserVal(Operando.conError());
}

/* El Operando guardado en un valor. Si la regla vino de una recuperacion de error puede no haber ninguno */
private Operando operandoEn(ParserVal valor) {
    if (valor == null || !(valor.obj instanceof Operando)) {
        return Operando.conError();
    }
    return (Operando) valor.obj;
}

/* Tema 33: para operar o comparar, los dos operandos tienen que ser del mismo tipo */
private String tipoEnComun(Operando a, Operando b, String verbo, int linea) {
    if (a.tieneError() || b.tieneError()) {
        return Operando.TIPO_ERROR;
    }
    if (esObjeto(a) || esObjeto(b)) {
        errorSemantico(linea, "no se puede " + verbo + " con objetos.");
        return Operando.TIPO_ERROR;
    }
    if (!a.getTipo().equals(b.getTipo())) {
        errorSemantico(linea, "no se puede " + verbo + " un " + a.getTipo() + " con un " + b.getTipo() + " sin tosf.");
        return Operando.TIPO_ERROR;
    }
    return a.getTipo();
}

/* + - * /. Si los dos operandos tienen valor conocido, el resultado tambien (tema 22).
   Esa cuenta se controla en cada paso, igual que en ejecucion: division por cero y rango del tipo */
private ParserVal operar(String operador, ParserVal izquierdo, ParserVal derecho, int linea) {
    Operando a = operandoEn(izquierdo);
    Operando b = operandoEn(derecho);
    String tipo = tipoEnComun(a, b, "operar", linea);
    if (tipo.equals(Operando.TIPO_ERROR)) {
        return operandoConError();
    }
    Number resultado = null;
    if (a.getValor() != null && b.getValor() != null) {
        if (operador.equals("/") && b.getValor().doubleValue() == 0.0) {
            errorSemantico(linea, "division por cero en una expresion conocida en compilacion.");
            return operandoConError();
        }
        resultado = ReduccionSimple.calcular(operador, a.getValor(), b.getValor(), tipo);
        if (fueraDeRango(tipo, resultado)) {
            errorSemantico(linea, "la operacion da " + resultado + ", que esta fuera del rango de " + tipo + ".");
            return operandoConError();
        }
    }
    int numero = codigo.agregar(new Terceto(operador, a, b, tipo));
    return new ParserVal(new Operando(numero, tipo, resultado));
}

/* < > <= >= == != */
private ParserVal comparar(String comparador, ParserVal izquierdo, ParserVal derecho, int linea) {
    Operando a = operandoEn(izquierdo);
    Operando b = operandoEn(derecho);
    String tipo = tipoEnComun(a, b, "comparar", linea);
    if (tipo.equals(Operando.TIPO_ERROR)) {
        return operandoConError();
    }
    int numero = codigo.agregar(new Terceto(comparador, a, b, Operando.TIPO_BOOLEANO));
    return new ParserVal(new Operando(numero, Operando.TIPO_BOOLEANO));
}

/* destino := valor, y tambien el = del tema 17. El valor de la asignacion es la variable */
private ParserVal asignar(ParserVal destino, ParserVal valor, int linea) {
    Operando d = operandoEn(destino);
    Operando v = operandoEn(valor);
    if (d.tieneError() || v.tieneError()) {
        return operandoConError();
    }
    if (esObjeto(d) || esObjeto(v)) {
        return asignarObjeto(d, v, linea);
    }
    if (!d.getTipo().equals(v.getTipo())) {
        if (d.getTipo().equals(EntradaTS.TIPO_SINGLEF) && v.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
            errorSemantico(linea, "falta la conversion tosf para asignar un shortint a un singlef.");
        } else {
            errorSemantico(linea, "no se puede asignar un " + v.getTipo() + " a un " + d.getTipo() + ".");
        }
        return operandoConError();
    }
    if (d.getSimbolo() != null && d.getSimbolo().getUso().equals(EntradaTS.USO_VARIABLE_COMPTIME)) {
        return asignarComptime(d.getSimbolo(), v, (int) destino.dval, linea);
    }
    codigo.agregar(new Terceto(":=", d, v, d.getTipo()));
    return new ParserVal(d);
}

/* Tema 22: la variable comptime no existe en ejecucion. Se guarda su valor y se sacan los tercetos
   que genero la expresion, desde marca. El valor de la asignacion es la constante */
private ParserVal asignarComptime(EntradaTS variable, Operando v, int marca, int linea) {
    codigo.descartarDesde(marca);
    String nombre = nombreSinAmbito(variable);
    if (controlesAbiertos > 0) {
        errorSemantico(linea, "no se puede asignar la variable comptime " + nombre + " dentro de un if o un from.");
        return operandoConError();
    }
    if (v.getValor() == null) {
        errorSemantico(linea, "a la variable comptime " + nombre + " solo se le puede asignar un valor conocido en compilacion.");
        return operandoConError();
    }
    variable.setValor(v.getValor());
    return new ParserVal(new Operando(lexico.getTablaDeSimbolos().constante(variable.getTipo(), v.getValor())));
}

private boolean fueraDeRango(String tipo, Number valor) {
    if (tipo.equals(EntradaTS.TIPO_SHORTINT)) {
        return valor.longValue() < AS11.MIN_ENTERO_CORTO || valor.longValue() > AS11.MAX_ENTERO_CORTO;
    }
    double modulo = Math.abs(valor.doubleValue());
    return modulo != 0.0 && (modulo <= AS12.MIN_FLOTANTE || modulo >= AS12.MAX_FLOTANTE);
}

/* Donde se usa una variable comptime va una constante con su valor actual */
private ParserVal valorComptime(ParserVal simbolo) {
    if (!(simbolo.obj instanceof EntradaTS)) {
        return simbolo;
    }
    EntradaTS variable = (EntradaTS) simbolo.obj;
    if (!variable.getUso().equals(EntradaTS.USO_VARIABLE_COMPTIME)) {
        return simbolo;
    }
    ParserVal valor;
    if (variable.getValor() == null) {
        errorSemantico(simbolo.ival, "la variable comptime " + nombreSinAmbito(variable) + " se usa antes de tener un valor.");
        valor = new ParserVal((Object) null);
    } else {
        valor = new ParserVal(lexico.getTablaDeSimbolos().constante(variable.getTipo(), variable.getValor()));
    }
    valor.ival = simbolo.ival;
    return valor;
}

private boolean esObjeto(Operando operando) {
    return operando.getSimbolo() != null && operando.getSimbolo().getUso().equals(EntradaTS.USO_OBJETO);
}

/* Tema 24: o1 := o2 vale si son de la misma clase o de clases con el mismo codigo */
private ParserVal asignarObjeto(Operando d, Operando v, int linea) {
    if (!esObjeto(d)) {
        errorSemantico(linea, "no se puede asignar un objeto a una variable numerica.");
        return operandoConError();
    }
    if (!esObjeto(v)) {
        errorSemantico(linea, "no se puede asignar un valor numerico a un objeto.");
        return operandoConError();
    }
    if (!d.getTipo().equals(v.getTipo())) {
        EntradaTS claseDestino = lexico.getTablaDeSimbolos().buscar(d.getTipo());
        EntradaTS claseValor = lexico.getTablaDeSimbolos().buscar(v.getTipo());
        if (claseDestino == null || claseValor == null || claseDestino.getCodigo().isEmpty()
                || !claseDestino.getCodigo().equals(claseValor.getCodigo())) {
            errorSemantico(linea, "no se puede asignar un objeto de clase " + nombreSinAmbito(v.getTipo())
                    + " a un objeto de clase " + nombreSinAmbito(d.getTipo()) + ": distinto codigo.");
            return operandoConError();
        }
    }
    codigo.agregar(new Terceto(":=", d, v, d.getTipo()));
    return new ParserVal(d);
}

/* Tema 29: obj[indice], desde 0. Con una constante se controla el rango y el tipo es el de ese atributo.
   Con una variable la posicion no se conoce al compilar: todos los atributos tienen que ser del mismo tipo */
private ParserVal accederAtributo(ParserVal objetoUsado, ParserVal indice, int linea) {
    if (!(objetoUsado.obj instanceof EntradaTS) || indice == null || !(indice.obj instanceof EntradaTS)) {
        return operandoConError();
    }
    EntradaTS objeto = (EntradaTS) objetoUsado.obj;
    EntradaTS clase = lexico.getTablaDeSimbolos().buscar(objeto.getTipo());
    EntradaTS valorIndice = (EntradaTS) indice.obj;
    if (clase == null || valorIndice.getTipo().isEmpty()) {
        return operandoConError();
    }
    String acceso = nombreSinAmbito(objeto) + "[" + nombreSinAmbito(valorIndice) + "]";
    if (!valorIndice.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
        errorSemantico(linea, "el indice de " + acceso + " tiene que ser shortint.");
        return operandoConError();
    }
    ArrayList<EntradaTS> atributos = clase.posiciones();
    String tipo;
    if (valorIndice.getUso().equals(EntradaTS.USO_CONSTANTE)) {
        int posicion = valorIndice.getValor().intValue();
        if (posicion < 0 || posicion >= atributos.size()) {
            errorSemantico(linea, "la clase " + nombreSinAmbito(clase) + " no tiene atributo en la posicion " + posicion + ".");
            return operandoConError();
        }
        tipo = atributos.get(posicion).getTipo();
    } else if (atributos.isEmpty()) {
        errorSemantico(linea, "la clase " + nombreSinAmbito(clase) + " no tiene atributos.");
        return operandoConError();
    } else {
        tipo = atributos.get(0).getTipo();
        for (EntradaTS atributo : atributos) {
            if (!atributo.getTipo().equals(tipo)) {
                errorSemantico(linea, "no se puede saber el tipo de " + acceso
                        + ": la clase " + nombreSinAmbito(clase) + " tiene atributos de distinto tipo.");
                return operandoConError();
            }
        }
    }
    int numero = codigo.agregar(new Terceto("[]", new Operando(objeto), new Operando(valorIndice), tipo));
    ParserVal valor = new ParserVal(new Operando(numero, tipo));
    valor.ival = linea;
    return valor;
}

/* Tema 33: tosf convierte una expresion entera a singlef */
private ParserVal convertir(ParserVal expresion, int linea) {
    Operando e = operandoEn(expresion);
    if (e.tieneError()) {
        return operandoConError();
    }
    if (!e.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
        errorSemantico(linea, "tosf solo convierte expresiones enteras.");
        return operandoConError();
    }
    int numero = codigo.agregar(new Terceto("TOSF", e, null, EntradaTS.TIPO_SINGLEF));
    Number valor = null;
    if (e.getValor() != null) {
        valor = e.getValor().doubleValue();
    }
    return new ParserVal(new Operando(numero, EntradaTS.TIPO_SINGLEF, valor));
}

/* Saltos del if */

/* BF con el destino sin completar. Si la condicion vino con error no se genera y devuelve -1 */
private int generarBF(ParserVal condicion) {
    Operando c = operandoEn(condicion);
    if (c.tieneError()) {
        return -1;
    }
    return codigo.agregar(new Terceto("BF", c, null, ""));
}

/* Al terminar el if se completan los saltos. Con else, el BF va al terceto que sigue al BI
   y el BI al que sigue al bloque del else. Sin else, el BF va al que sigue al bloque. */
private void cerrarIf(ParserVal encabezado, ParserVal inicioElse) {
    controlesAbiertos--;
    int bf = encabezado.ival;
    if (inicioElse == null) {
        if (bf >= 0) {
            codigo.completarSalto(bf, codigo.proximoNumero());
        }
        return;
    }
    int bi = inicioElse.ival;
    if (bf >= 0) {
        codigo.completarSalto(bf, bi + 1);
    }
    codigo.completarSalto(bi, codigo.proximoNumero());
}

/* pout de una cadena o de una expresion: (POUT, valor, -). Un objeto no se puede imprimir */
private void generarPout(ParserVal valor, int linea) {
    Operando o = operandoEn(valor);
    if (o.tieneError()) {
        return;
    }
    if (esObjeto(o)) {
        errorSemantico(linea, "no se puede imprimir un objeto en pout.");
        return;
    }
    codigo.agregar(new Terceto("POUT", o, null, ""));
}

/* Tema 14: from ID := CTE1 to CTE2 by CTE3 repeat bloque */

/* Chequea el encabezado y genera la asignacion inicial, la condicion y el BF.
   Devuelve los datos para cerrar el bucle, o un valor sin datos si hubo algun error. */
private ParserVal abrirFrom(ParserVal id, ParserVal desde, ParserVal hasta, ParserVal paso, int linea) {
    Operando variable = operandoEn(operandoDe(usarControlFrom(id)));
    boolean hayError = variable.tieneError();
    if (!hayError && !variable.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
        errorSemantico(linea, "la variable de control del from tiene que ser shortint.");
        hayError = true;
    }
    EntradaTS inicial = constanteEntera(desde, "el valor inicial", linea);
    EntradaTS valorFinal = constanteEntera(hasta, "el valor final", linea);
    EntradaTS incremento = constanteEntera(paso, "el paso", linea);
    if (inicial == null || valorFinal == null || incremento == null) {
        return new ParserVal();
    }
    if (incremento.getValor().intValue() <= 0) {
        errorSemantico(linea, "el paso del bucle from debe ser estrictamente positivo.");
        return new ParserVal();
    }
    if (hayError) {
        return new ParserVal();
    }

    // CTE1 y CTE2 son constantes: el sentido del bucle se decide al compilar
    boolean ascendente = inicial.getValor().intValue() <= valorFinal.getValor().intValue();
    String comparador = ">";
    if (ascendente) {
        comparador = "<";
    }

    // se recorre el bucle con las constantes para ver que la variable no se pase de shortint
    int valor = inicial.getValor().intValue();
    int fin = valorFinal.getValor().intValue();
    int salto = incremento.getValor().intValue();
    if (ascendente) {
        while (valor < fin) {
            valor = valor + salto;
        }
    } else {
        while (valor > fin) {
            valor = valor - salto;
        }
    }
    if (valor < AS11.MIN_ENTERO_CORTO || valor > AS11.MAX_ENTERO_CORTO) {
        errorSemantico(linea, "la variable del from se pasa del rango de shortint en la ultima vuelta.");
        return new ParserVal();
    }

    codigo.agregar(new Terceto(":=", variable, new Operando(inicial), EntradaTS.TIPO_SHORTINT));
    int condicion = codigo.agregar(new Terceto(comparador, variable, new Operando(valorFinal), Operando.TIPO_BOOLEANO));
    int saltoFalso = codigo.agregar(new Terceto("BF", new Operando(condicion, Operando.TIPO_BOOLEANO), null, ""));
    return new ParserVal(new DatosFrom(variable, new Operando(incremento), ascendente, condicion, saltoFalso));
}

/* Las tres constantes del from tienen que ser enteras. Devuelve null si no lo es */
private EntradaTS constanteEntera(ParserVal constante, String cual, int linea) {
    if (constante == null || !(constante.obj instanceof EntradaTS)) {
        return null;
    }
    EntradaTS entrada = (EntradaTS) constante.obj;
    if (!entrada.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
        errorSemantico(linea, cual + " del from tiene que ser una constante entera.");
        return null;
    }
    return entrada;
}

/* Al terminar el bloque: actualiza la variable, vuelve a la condicion y completa el BF */
private void cerrarFrom(ParserVal encabezado) {
    controlesAbiertos--;
    if (encabezado == null || !(encabezado.obj instanceof DatosFrom)) {
        return;
    }
    DatosFrom datos = (DatosFrom) encabezado.obj;
    String operador = "-";
    if (datos.esAscendente()) {
        operador = "+";
    }
    int nuevoValor = codigo.agregar(new Terceto(operador, datos.getVariable(), datos.getPaso(), EntradaTS.TIPO_SHORTINT));
    codigo.agregar(new Terceto(":=", datos.getVariable(), new Operando(nuevoValor, EntradaTS.TIPO_SHORTINT), EntradaTS.TIPO_SHORTINT));
    codigo.agregar(new Terceto("BI", new Operando(datos.getCondicion(), Operando.TIPO_BOOLEANO), null, ""));
    codigo.completarSalto(datos.getSaltoFalso(), codigo.proximoNumero());
}

/* Funciones: invocaciones y retornos */

/* La funcion donde esta el ret que se esta leyendo. null en el programa principal */
private EntradaTS funcionActual() {
    if (funciones.isEmpty()) {
        return null;
    }
    return funciones.get(funciones.size() - 1);
}

/* El nombre sin el ambito: f:prueba -> f */
private String nombreSinAmbito(EntradaTS entrada) {
    return nombreSinAmbito(entrada.getLexema());
}

private String nombreSinAmbito(String lexema) {
    int corte = lexema.indexOf(':');
    if (corte < 0) {
        return lexema;
    }
    return lexema.substring(0, corte);
}

/* f(p1, p2): controla los parametros, copia cada real en su formal y despues va el CALL */
private ParserVal invocar(ParserVal funcionUsada, ParserVal reales, int linea) {
    if (!(funcionUsada.obj instanceof EntradaTS)) {
        return operandoConError();
    }
    EntradaTS funcion = (EntradaTS) funcionUsada.obj;
    if (funcion.getUso().equals(EntradaTS.USO_FUNCION_AUTO) && funciones.contains(funcion)) {
        errorSemantico(linea, "no se puede invocar una auto function dentro de su cuerpo porque todavia no se conoce su tipo de retorno.");
        return operandoConError();
    }
    return llamar(funcion, reales, linea, null);
}

/* obj.m(p1, p2): m se busca en la clase del objeto */
private ParserVal invocarMetodo(ParserVal objetoUsado, ParserVal idMetodo, ParserVal reales, int linea) {
    String nombreMetodo = lexemaDe(idMetodo);
    quitarEntradaDelLexico(nombreMetodo);
    if (!(objetoUsado.obj instanceof EntradaTS)) {
        return operandoConError();
    }
    EntradaTS objeto = (EntradaTS) objetoUsado.obj;
    EntradaTS clase = lexico.getTablaDeSimbolos().buscar(objeto.getTipo());
    if (clase == null) {
        // la clase del objeto no existe: ese error ya se informo al declararlo
        return operandoConError();
    }
    EntradaTS metodo = buscarMetodo(clase, nombreMetodo);
    if (metodo == null) {
        errorSemantico(idMetodo.ival, "el metodo " + nombreMetodo + " no esta declarado en la clase "
                + nombreSinAmbito(clase) + ".");
        return operandoConError();
    }
    return llamar(metodo, reales, linea, new Operando(objeto));
}

/* Busca un metodo en una clase (ca:prueba -> m:prueba:ca) o en las clases de las que hereda */
private EntradaTS buscarMetodo(EntradaTS clase, String nombre) {
    EntradaTS metodo = buscarEnClase(clase, nombre);
    if (metodo == null || !metodo.getUso().equals(EntradaTS.USO_METODO)) {
        return null;
    }
    return metodo;
}

/* El ambito que abre una clase: ca:prueba -> prueba:ca */
private String ambitoDeClase(EntradaTS clase) {
    String lexema = clase.getLexema();
    int corte = lexema.indexOf(':');
    return lexema.substring(corte + 1) + ":" + lexema.substring(0, corte);
}

/* Controla los parametros, copia cada real en su formal y genera el CALL.
   En un metodo, el objeto va como segundo operando del CALL */
private ParserVal llamar(EntradaTS funcion, ParserVal reales, int linea, Operando objeto) {
    String nombre = nombreSinAmbito(funcion);
    ArrayList<ParserVal> lista = elementos(reales);
    ArrayList<EntradaTS> formales = funcion.getParametros();
    if (lista.size() != formales.size()) {
        String palabra = " parametros";
        if (formales.size() == 1) {
            palabra = " parametro";
        }
        errorSemantico(linea, nombre + " recibe " + formales.size() + palabra + " y se le pasan " + lista.size() + ".");
        return operandoConError();
    }
    boolean hayError = false;
    for (int i = 0; i < lista.size(); i++) {
        Operando real = operandoEn(lista.get(i));
        String esperado = formales.get(i).getTipo();
        if (real.tieneError()) {
            hayError = true;
        } else if (!esperado.isEmpty() && !esperado.equals(real.getTipo())) {
            if (esperado.equals(EntradaTS.TIPO_SINGLEF) && real.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
                errorSemantico(linea, "el parametro " + (i + 1) + " de " + nombre + " es singlef: falta la conversion tosf.");
            } else {
                errorSemantico(linea, "el parametro " + (i + 1) + " de " + nombre + " es " + esperado
                        + " y se le pasa un " + nombreSinAmbito(real.getTipo()) + ".");
            }
            hayError = true;
        }
    }
    if (hayError) {
        return operandoConError();
    }

    // pasaje por copia, en el orden de los parametros
    for (int i = 0; i < lista.size(); i++) {
        EntradaTS formal = formales.get(i);
        codigo.agregar(new Terceto(":=", new Operando(formal), operandoEn(lista.get(i)), formal.getTipo()));
    }
    int llamada = codigo.agregar(new Terceto("CALL", new Operando(funcion), objeto, funcion.getTipo()));
    if (funcion.getTipo().isEmpty()) {
        return operandoConError();
    }
    return new ParserVal(new Operando(llamada, funcion.getTipo()));
}

/* ret(expr). En una funcion comun el tipo tiene que coincidir; en una auto function se anota para
   calcular su tipo al cerrarla; en el programa principal no se controla */
private void generarRet(ParserVal expresion, int linea) {
    Operando valor = operandoEn(expresion);
    if (valor.tieneError()) {
        return;
    }
    if (esObjeto(valor)) {
        errorSemantico(linea, "no se puede retornar un objeto.");
        return;
    }
    EntradaTS funcion = funcionActual();
    if (funcion != null && funcion.getUso().equals(EntradaTS.USO_FUNCION_AUTO)) {
        if (valor.getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            autoDevuelveSinglef = true;
        } else if (valor.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
            autoDevuelveShortint = true;
        }
    } else if (funcion != null && !funcion.getTipo().isEmpty() && !funcion.getTipo().equals(valor.getTipo())) {
        if (funcion.getTipo().equals(EntradaTS.TIPO_SINGLEF) && valor.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
            errorSemantico(linea, "falta la conversion tosf para devolver un shortint en una funcion singlef.");
        } else {
            errorSemantico(linea, "no se puede devolver un " + valor.getTipo() + " en una funcion " + funcion.getTipo() + ".");
        }
        return;
    }
    codigo.agregar(new Terceto("RET", valor, null, valor.getTipo()));
}

/* Tema 21: el tipo mas abarcativo de los ret. Sin ningun ret valido queda vacio */
private String tipoDeAutoFuncion() {
    if (autoDevuelveSinglef) {
        return EntradaTS.TIPO_SINGLEF;
    }
    if (autoDevuelveShortint) {
        return EntradaTS.TIPO_SHORTINT;
    }
    return "";
}

/* Al final de cada funcion: (RET, 0$s, -) o (RET, 0.0, -) segun su tipo */
private void generarRetornoPorDefecto(String tipo) {
    if (tipo.equals(EntradaTS.TIPO_SHORTINT) || tipo.equals(EntradaTS.TIPO_SINGLEF)) {
        codigo.agregar(new Terceto("RET", new Operando(lexico.getTablaDeSimbolos().constante(tipo, 0)), null, tipo));
    }
}

/* Listas que se arman en el valor de las reglas (variables, parametros, objetos) */
private ParserVal nuevaLista(ParserVal primero) {
    ArrayList<ParserVal> lista = new ArrayList<>();
    lista.add(primero);
    return new ParserVal(lista);
}

private ParserVal agregarALista(ParserVal lista, ParserVal elemento) {
    elementos(lista).add(elemento);
    return lista;
}

private ArrayList<ParserVal> elementos(ParserVal lista) {
    if (lista == null || !(lista.obj instanceof ArrayList)) {
        return new ArrayList<>();
    }
    return (ArrayList<ParserVal>) lista.obj;
}

/* Funciones auto */

private void abrirAutoFuncion() {
    autoFuncionTieneRet = false;
    autoDevuelveShortint = false;
    autoDevuelveSinglef = false;
    lineaAutoFuncion = lexico.getLineaActual();
    estructura("Declaracion de funcion auto");
}

/* Registra la presencia de ret en la funcion actual */
private void registrarRet() {
    autoFuncionTieneRet = true;
}

private void cerrarAutoFuncion() {
    if (!autoFuncionTieneRet) {
        errorSintactico(lineaAutoFuncion, "la funcion auto no tiene ninguna sentencia ret.");
    }
}

/* Control de constantes y signo */

/* Valida rango superior de constantes enteras positivas (maximo 127) */
private void controlarEnteroPositivo(ParserVal valor) {
    EntradaTS entrada = (EntradaTS) valor.obj;
    long numero = entrada.getValor().longValue();

    if (numero > AS11.MAX_ENTERO_CORTO) {
        lexico.informarError(lexico.getLineaActual(), "la constante entera \""
                + entrada.getLexema() + "\" esta fuera del rango "
                + AS11.MIN_ENTERO_CORTO + " a " + AS11.MAX_ENTERO_CORTO + ".");
    }
}

/* Aplica signo negativo a constante entera y valida rango inferior (-128) */
private ParserVal negarEntero(ParserVal valor) {
    EntradaTS positiva = (EntradaTS) valor.obj;

    if (positiva.getValor().longValue() > AS11.MAX_ENTERO_CORTO) {
        lexico.getTablaDeSimbolos().eliminar(positiva.getLexema());
    }
    long negativo = -positiva.getValor().longValue();
    String lexema = "-" + positiva.getLexema();

    if (negativo < AS11.MIN_ENTERO_CORTO) {
        lexico.informarError(lexico.getLineaActual(), "la constante entera \""
                + lexema + "\" esta fuera del rango "
                + AS11.MIN_ENTERO_CORTO + " a " + AS11.MAX_ENTERO_CORTO + ".");
        return valor;
    }

    EntradaTS negativa = lexico.getTablaDeSimbolos().buscarOInsertar(lexema,
            new EntradaTS(lexema, EntradaTS.TIPO_SHORTINT, EntradaTS.USO_CONSTANTE, (int) negativo));
    estructura("Constante negativa " + lexema);
    return new ParserVal(negativa);
}

/* Aplica signo negativo a constante flotante y la registra en la TS */
private ParserVal negarFlotante(ParserVal valor) {
    EntradaTS positiva = (EntradaTS) valor.obj;
    double negativo = -positiva.getValor().doubleValue();
    String lexema = "-" + positiva.getLexema();

    EntradaTS negativa = lexico.getTablaDeSimbolos().buscarOInsertar(lexema,
            new EntradaTS(lexema, EntradaTS.TIPO_SINGLEF, EntradaTS.USO_CONSTANTE, negativo));
    estructura("Constante negativa " + lexema);
    return new ParserVal(negativa);
}

/* Salidas */

public void imprimirTokens() {
    System.out.println("TOKENS DETECTADOS");
    for (String t : tokens) {
        System.out.println(t);
    }
}

public void imprimirEstructuras() {
    System.out.println();
    System.out.println("ESTRUCTURAS SINTACTICAS DETECTADAS");
    if (estructuras.isEmpty()) {
        System.out.println("(ninguna)");
    }
    for (String e : estructuras) {
        System.out.println(e);
    }
}
