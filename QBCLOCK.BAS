DEFDBL A-Z

CONST PI = 3.14159265358979
CONST XC = 320
CONST YC = 175
CONST RADIUS = 140
CONST HANDLEN = 120
CONST FRAMES = 20

SCREEN 9,,0,0

DIM T$ AS STRING
DIM OLDT$ AS STRING

'---------------------------------------
' Initialize previous angle
'---------------------------------------

GOSUB GetAngle
PrevAngle = Angle

OLDT$ = TIME$

DO

    IF INKEY$ <> "" THEN END

    '-----------------------------------
    ' Wait until the second changes
    '-----------------------------------

    DO
        T$ = TIME$
        IF INKEY$ <> "" THEN END
    LOOP UNTIL T$ <> OLDT$

    OLDT$ = T$

    GOSUB GetAngle

    NewAngle = Angle

    '-----------------------------------
    ' Animate movement
    '-----------------------------------

    FOR F = 0 TO FRAMES

        U = F / FRAMES

        ' Smoothstep S-curve
        S = U * U * (3 - 2 * U)

        CurAngle = PrevAngle + (NewAngle - PrevAngle) * S

        APage = (F MOD 2)
        VPage = 1 - APage

        SCREEN 9,,APage,VPage

        CLS

        GOSUB DrawClock

        X2 = XC + HANDLEN * SIN(CurAngle)
        Y2 = YC - HANDLEN * COS(CurAngle)

        LINE (XC, YC)-(X2, Y2), 15

        SCREEN 9,,VPage,APage

    NEXT F

    PrevAngle = NewAngle

LOOP

'=====================================================
' Draw clock face
'=====================================================

DrawClock:

CIRCLE (XC, YC), RADIUS, 7

FOR I = 0 TO 59

    A = I * PI / 30

    IF I MOD 5 = 0 THEN
        R1 = RADIUS - 12
    ELSE
        R1 = RADIUS - 5
    END IF

    X1 = XC + R1 * SIN(A)
    Y1 = YC - R1 * COS(A)

    X2 = XC + RADIUS * SIN(A)
    Y2 = YC - RADIUS * COS(A)

    LINE (X1, Y1)-(X2, Y2), 7

NEXT I

RETURN

'=====================================================
' Calculate angle from current seconds
'=====================================================

GetAngle:

T$ = TIME$

SEC = VAL(MID$(T$, 7, 2))

Angle = SEC * PI / 30

RETURN