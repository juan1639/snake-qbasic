DECLARE SUB autoColision ()
DECLARE SUB mostrarMarcadores ()
DECLARE SUB checkLimites ()
DECLARE SUB checkColisionManzana ()
DECLARE SUB leerTeclado ()
DECLARE SUB updatesGenerales ()
DECLARE SUB sortearPosicionManzana ()
DECLARE SUB dibujaManzana ()
DECLARE SUB dibujaSnake ()
DECLARE SUB soniquete (tono1 AS INTEGER, tono2 AS INTEGER)

'=================================================
'
'                    S N A K E
'
'               By Juan Eguia, 2025
'
'-------------------------------------------------
'               C O N S T A N T E S
'-------------------------------------------------
CONST anchoPantalla = 320'  pixels
CONST altoPantalla = 200'   pixels

CONST maxLongitudSnake = 500
CONST colorSnake = 6
CONST colorManzana = 4

'-------------------------------------------------
'               T Y P E s
'-------------------------------------------------
TYPE snake
    x AS INTEGER
    y AS INTEGER
    ancho AS INTEGER
    alto AS INTEGER
    direccionX AS INTEGER
    direccionY AS INTEGER
END TYPE

TYPE manzana
    x AS INTEGER
    y AS INTEGER
    ancho AS INTEGER
    alto AS INTEGER
    comida AS INTEGER
END TYPE

'-------------------------------------------------
'          RESERVAR ESPACIO EN MEMORIA
'-------------------------------------------------
DIM SHARED snake(maxLongitudSnake) AS snake
DIM SHARED manzana AS manzana

DIM a AS INTEGER
DIM SHARED longActual AS INTEGER

DIM SHARED score AS INTEGER
DIM SHARED record AS INTEGER

DIM SHARED tecla$
DIM SHARED gameover AS INTEGER
DIM SHARED salir AS INTEGER
DIM SHARED ralentizacion AS INTEGER
DIM SHARED aceleracionRal AS INTEGER

'=================================================
'            COMIENZO PROGRAMA PRINCIPAL
'
'           ( SCREEN 320 x 200 | TXT 40 x 24 )
'-------------------------------------------------
SCREEN 7
COLOR 15, 2
CLS

RANDOMIZE TIMER
record = 0

'=================================================
'          B U C L E   PRE-POST JUEGO
'-------------------------------------------------
DO
    updatesGenerales
    sortearPosicionManzana
    mostrarMarcadores

    COLOR 14, 2
    LOCATE 8, 8
    PRINT " Controles: ";

    COLOR 6, 2
    PRINT " w  s  a  d "

    COLOR 15, 2
    LOCATE 5, 5
    PRINT " Pulse Espacio para comenzar... "
    WHILE INKEY$ <> CHR$(32): WEND
    CLS

    '=================================================
    '          B U C L E   P R I N C I P A L
    '-------------------------------------------------
    DO
        leerTeclado
        dibujaManzana
        dibujaSnake
        checkColisionManzana
        autoColision
        checkLimites
        mostrarMarcadores

        FOR a = 0 TO ralentizacion
            leerTeclado
        NEXT a

    LOOP UNTIL gameover = 1 OR salir = 1

    SOUND 80, 5

    COLOR 4, 2
    LOCATE 12, 15
    PRINT " Game Over "
    COLOR 15, 2

    IF score > record THEN record = score

LOOP UNTIL salir = 1

'------------ FIN PROGRAMA PRINCIPAL ------------
soniquete 50, 500
SYSTEM

SUB autoColision

    DIM longitud AS INTEGER

    FOR longitud = 2 TO longActual

        IF snake(1).x = snake(longitud).x AND snake(1).y = snake(longitud).y THEN
            gameover = 1
        END IF

    NEXT longitud

END SUB

SUB checkColisionManzana

    IF snake(1).x = manzana.x AND snake(1).y = manzana.y THEN
        sortearPosicionManzana
        score = score + 1
        longActual = longActual + 1
        soniquete 900, 1200

        IF ralentizacion > 0 THEN
            ralentizacion = ralentizacion + aceleracionRal
        END IF
    END IF

END SUB

SUB checkLimites

    IF snake(1).x + snake(1).ancho > anchoPantalla OR snake(1).x < 0 THEN
        gameover = 1
        EXIT SUB
    END IF

    IF snake(1).y + snake(1).alto > altoPantalla OR snake(1).y < 0 THEN
        gameover = 1
        EXIT SUB
    END IF

END SUB

SUB dibujaManzana

    centroX = manzana.x + (manzana.ancho / 2)
    centroY = manzana.y + (manzana.alto / 2)

    'LINE (manzana.x, manzana.y)-STEP(manzana.ancho, manzana.alto), colorManzana, BF

    CIRCLE (centroX, centroY), (manzana.ancho / 2) - 1, colorManzana, , , 1
    PAINT (centroX, centroY), colorManzana, colorManzana

END SUB

SUB dibujaSnake

    DIM longitud AS INTEGER

    FOR longitud = longActual TO 1 STEP -1

        IF longitud = longActual THEN
            LINE (snake(longitud).x, snake(longitud).y)-STEP(snake(1).ancho, snake(1).alto), 0, BF
        END IF

        IF longitud > 1 THEN
            snake(longitud).x = snake(longitud - 1).x
            snake(longitud).y = snake(longitud - 1).y
        END IF

        IF longitud = 1 THEN
            snake(longitud).x = snake(longitud).x + snake(1).direccionX * snake(1).ancho
            snake(longitud).y = snake(longitud).y + snake(1).direccionY * snake(1).alto
            LINE (snake(longitud).x, snake(longitud).y)-STEP(snake(1).ancho, snake(1).alto), colorSnake, BF
        END IF

    NEXT longitud

END SUB

SUB leerTeclado

    tecla$ = INKEY$

    IF (tecla$ = "w" OR tecla$ = "W") AND snake(1).direccionY <> 1 THEN
        snake(1).direccionX = 0
        snake(1).direccionY = -1
    END IF

    IF (tecla$ = "s" OR tecla$ = "S") AND snake(1).direccionY <> -1 THEN
        snake(1).direccionX = 0
        snake(1).direccionY = 1
    END IF

    IF (tecla$ = "a" OR tecla$ = "A") AND snake(1).direccionX <> 1 THEN
        snake(1).direccionX = -1
        snake(1).direccionY = 0
    END IF

    IF (tecla$ = "d" OR tecla$ = "D") AND snake(1).direccionX <> -1 THEN
        snake(1).direccionX = 1
        snake(1).direccionY = 0
    END IF

    IF tecla$ = CHR$(27) THEN salir = 1

END SUB

SUB mostrarMarcadores

    COLOR 14, 2
    LOCATE 1, 1
    PRINT " Score: ";
   
    COLOR 15, 2
    PRINT USING "##"; score

    COLOR 14, 2
    LOCATE 1, 19
    PRINT " Record: ";
   
    COLOR 15, 2
    PRINT USING "##"; record
   
END SUB

SUB soniquete (tono1 AS INTEGER, tono2 AS INTEGER)

    FOR a = tono1 TO tono2 STEP 25
        SOUND a, .1
    NEXT a

END SUB

SUB sortearPosicionManzana

    manzana.x = INT(RND * INT(anchoPantalla / manzana.ancho)) * manzana.ancho

    DO
        manzana.y = INT(RND * INT(altoPantalla / manzana.alto)) * manzana.alto
    LOOP UNTIL manzana.y > 0

END SUB

SUB updatesGenerales

    score = 0

    gameover = 0
    salir = 0
    ralentizacion = 200
    aceleracionRal = -5

    longActual = 1

    snake(1).x = anchoPantalla / 2
    snake(1).y = altoPantalla / 2
    snake(1).ancho = 10
    snake(1).alto = 10
    snake(1).direccionX = -1
    snake(1).direccionY = 0

    manzana.ancho = 10
    manzana.alto = 10
    manzana.comida = 0

END SUB

