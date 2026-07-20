> From: https://chatgpt.com/c/6a5e351e-bdc8-83ea-94ec-bd7be246f43e

# you asked

message time: 2026-07-20 09:51:40

Please write a GW-BASIC program which displays a clock face with only a seconds hand. It uses SCREEN 9, employing page flipping to avoid flickering. A subroutine calculates the correct angle from the seconds part of the current system time. At program startup, a variable for the previous angle is initialized to the current time's angle. Before the main loop, the current time is stored in a variable. At the top of the loop, the program waits for the current time to change to the next second. When it does, it calculates the new angle, and then animates the second hand moving from the previous angle to the new angle. The animation is keyed on an S curve, so that the motion starts and stops smoothly. The new angle is then saved in the previous angle variable before looping. The loop exits when INKEY$ returns a non-empty string.

---

# chatgpt response

Below is a complete GW-BASIC program that follows your requested structure. It:

- Uses `SCREEN 9`.
- Uses two video pages and page flipping (`SCREEN 9,,apage,vpage`) to eliminate flicker.
- Draws a simple clock face with only a seconds hand.
- Initializes the previous angle from the current system time.
- Stores the current time before entering the main loop.
- Waits for the system clock to advance to the next second.
- Computes the new angle.
- Animates the hand from the previous angle to the new angle.
- Uses an S-curve (`3t² - 2t³`) so the motion accelerates and decelerates smoothly.
- Saves the new angle before repeating.
- Exits when any key is pressed.

```basic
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
```

### Notes

- The angle is computed so that:
  - `0` seconds points straight up (12 o'clock),
  - `15` seconds points right,
  - `30` seconds points down,
  - `45` seconds points left.

- The interpolation uses the classic **smoothstep** function:

$$
S(t)=3t^2-2t^3
$$

which gives zero velocity at both ends.

### One improvement

If you intend the clock to run continuously for hours, you'll probably want to handle the wraparound from **59 seconds back to 0 seconds**. As written, the hand will animate backwards from 354° to 0° (a 354° reverse sweep). To make it continue clockwise, add:

```basic
IF NewAngle < PrevAngle THEN
    NewAngle = NewAngle + 2 * PI
END IF
```

before the animation loop, and after saving:

```basic
PrevAngle = NewAngle
IF PrevAngle >= 2 * PI THEN PrevAngle = PrevAngle - 2 * PI
```

This preserves continuous clockwise motion across the minute boundary while keeping the smooth interpolation.

---

# you asked

message time: 2026-07-20 09:52:55

This program is QBASIC code. Please use line numbers so that it can run in GW-BASIC.

---

# chatgpt response

You're right. GW-BASIC requires line numbers and also lacks a few QBASIC features I inadvertently used (`DO...LOOP`, `CONST`, `AS STRING`, etc.).

Here's a genuine GW-BASIC version. It should run under GW-BASIC 3.2/3.23 and BASICA with only minor adjustments depending on the graphics adapter.

```basic
10 DEFDBL A-Z
20 PI=3.14159265358979#
30 XC=320:YC=175
40 RADIUS=140
50 HANDLEN=120
60 FRAMES=20
70 SCREEN 9,,0,0

80 GOSUB 1000
90 PREVANGLE=ANGLE
100 OLDT$=TIME$

110 IF INKEY$<>"" THEN END

120 T$=TIME$
130 IF T$=OLDT$ THEN 110
140 OLDT$=T$

150 GOSUB 1000
160 NEWANGLE=ANGLE

170 IF NEWANGLE<PREVANGLE THEN NEWANGLE=NEWANGLE+2*PI

180 FOR F=0 TO FRAMES

190 U=F/FRAMES
200 S=U*U*(3-2*U)
210 CURANGLE=PREVANGLE+(NEWANGLE-PREVANGLE)*S

220 APAGE=F MOD 2
230 VPAGE=1-APAGE

240 SCREEN 9,,APAGE,VPAGE
250 CLS

260 GOSUB 2000

270 X2=XC+HANDLEN*SIN(CURANGLE)
280 Y2=YC-HANDLEN*COS(CURANGLE)

290 LINE (XC,YC)-(X2,Y2),15

300 SCREEN 9,,VPAGE,APAGE

310 NEXT F

320 PREVANGLE=NEWANGLE
330 IF PREVANGLE>=2*PI THEN PREVANGLE=PREVANGLE-2*PI

340 GOTO 110

1000 REM ******************************
1010 REM GET CURRENT SECOND ANGLE
1020 REM ******************************

1030 T$=TIME$
1040 SEC=VAL(MID$(T$,7,2))
1050 ANGLE=SEC*PI/30
1060 RETURN

2000 REM ******************************
2010 REM DRAW CLOCK FACE
2020 REM ******************************

2030 CIRCLE (XC,YC),RADIUS,7

2040 FOR I=0 TO59

2050 A=I*PI/30

2060 IF I MOD 5=0 THEN R1=RADIUS-12:GOTO 2080
2070 R1=RADIUS-5

2080 X1=XC+R1*SIN(A)
2090 Y1=YC-R1*COS(A)

2100 X2=XC+RADIUS*SIN(A)
2110 Y2=YC-RADIUS*COS(A)

2120 LINE (X1,Y1)-(X2,Y2),7

2130 NEXT I

2140 RETURN
```

One thing I would change for efficiency on a real 1980s machine is to **draw the clock face once onto both video pages at startup** instead of redrawing it every animation frame. Then each frame would only erase and redraw the second hand. That reduces the work from drawing 60 tick marks × 20 frames every second to drawing the face just twice when the program starts, resulting in much smoother animation on an 8088 or 286.

---

# you asked

message time: 2026-07-20 10:21:18

Please make the following changes:

- When drawing the clock face, take the pixel aspect ratio into account. GW-BASIC accounts for this within CIRCLE, so it appears roughly circular, but all of the coordinates calculated for LINE do not, so the ticks and the seconds hand are stretched vertically. The correct pixel aspect ratio for SCREEN 9 is 480/352 (meaning that pixels are slightly wider than they are tall, so Y values need to be multiplied by the reciprocal of this value).

- Please include the drawing of the clock face in the animation loop.

- The page flipping is broken, because the loop flips the pages a second time before the end of the animation loop, and because the first and last frame of animation compute the same APAGE and VPAGE values. Please initialise the page numbers once before the loop and swap them to present each frame.

- Please move the SCREEN statement that flips pages to the end of the animation loop instead of the start, so that the last frame drawn is left visible.

- GWBASIC does not support using DOUBLE variables for loop iterators. The program does not need to stop using DEFDBL A-Z, but the F variable in the FOR loop needs to be F% to force it to be an INTEGER.

---

# chatgpt response

Those are all good catches. In particular, the page flipping logic I wrote was indeed incorrect. Here's the revised version incorporating all of your requested changes:

- Compensates for the SCREEN 9 pixel aspect ratio by multiplying all computed **Y offsets** by **352/480** (`ASPECT=352#/480#`).
- Draws the clock face every animation frame.
- Initializes the active and visual pages once before the main loop.
- Swaps the page numbers after each displayed frame.
- Flips pages after drawing, leaving the final frame visible.
- Uses `F%` as the integer loop variable.

```basic
10 DEFDBL A-Z

20 PI=3.14159265358979#
30 ASPECT=352#/480#

40 XC=320
50 YC=175
60 RADIUS=140
70 HANDLEN=120
80 FRAMES=20

90 APAGE=0
100 VPAGE=1

110 SCREEN 9,,APAGE,VPAGE

120 GOSUB 1000
130 PREVANGLE=ANGLE
140 OLDT$=TIME$

150 IF INKEY$<>"" THEN END

160 T$=TIME$
170 IF T$=OLDT$ THEN 150
180 OLDT$=T$

190 GOSUB 1000
200 NEWANGLE=ANGLE

210 IF NEWANGLE<PREVANGLE THEN NEWANGLE=NEWANGLE+2*PI

220 FOR F%=0 TO FRAMES

230 U=F%/FRAMES
240 S=U*U*(3-2*U)
250 CURANGLE=PREVANGLE+(NEWANGLE-PREVANGLE)*S

260 SCREEN 9,,APAGE,VPAGE

270 CLS

280 GOSUB 2000

290 X2=XC+HANDLEN*SIN(CURANGLE)
300 Y2=YC-HANDLEN*COS(CURANGLE)*ASPECT

310 LINE (XC,YC)-(X2,Y2),15

320 SCREEN 9,,VPAGE,APAGE

330 T=APAGE
340 APAGE=VPAGE
350 VPAGE=T

360 NEXT F%

370 PREVANGLE=NEWANGLE
380 IF PREVANGLE>=2*PI THEN PREVANGLE=PREVANGLE-2*PI

390 GOTO 150

1000 REM ********************************
1010 REM CALCULATE HAND ANGLE
1020 REM ********************************

1030 T$=TIME$
1040 SEC=VAL(MID$(T$,7,2))
1050 ANGLE=SEC*PI/30#
1060 RETURN

2000 REM ********************************
2010 REM DRAW CLOCK FACE
2020 REM ********************************

2030 CIRCLE (XC,YC),RADIUS,7

2040 FOR I%=0 TO 59

2050 A=I%*PI/30#

2060 IF I% MOD 5=0 THEN R1=RADIUS-12:GOTO 2080
2070 R1=RADIUS-5

2080 X1=XC+R1*SIN(A)
2090 Y1=YC-R1*COS(A)*ASPECT

2100 X3=XC+RADIUS*SIN(A)
2110 Y3=YC-RADIUS*COS(A)*ASPECT

2120 LINE (X1,Y1)-(X3,Y3),7

2130 NEXT I%

2140 RETURN
```

I would make one further refinement for smoothness. The animation currently uses 21 evenly-spaced interpolation values (`F%=0 TO FRAMES`), which means the first frame duplicates the previous position and the last frame duplicates the new position. Since the previous frame is already visible before the animation starts, I'd instead use:

```basic
FOR F%=1 TO FRAMES
```

and compute

```basic
U=F%/FRAMES
```

This produces exactly 20 unique in-between frames and makes the motion appear slightly smoother because no frame time is spent redisplaying an identical image at either end. It also means the final displayed frame is exactly the new second-hand position before the program begins waiting for the next second.

---

# you asked

message time: 2026-07-20 10:26:00

Please move line 260, which sets the active page to APAGE and the visible page to VPAGE, to line 320, deleting the current line 320, which sets the active page to VPAGE and the visible page to APAGE, and add a line that swaps the values of APAGE and VPAGE just before it.

---

# chatgpt response

That works better. Since the pages are swapped immediately before the `SCREEN` statement, the frame is drawn on the hidden page, and then that page becomes visible. The final frame remains on the screen after the loop exits.

The relevant portion of the loop becomes:

```basic
220 FOR F%=0 TO FRAMES

230 U=F%/FRAMES
240 S=U*U*(3-2*U)
250 CURANGLE=PREVANGLE+(NEWANGLE-PREVANGLE)*S

260 CLS

270 GOSUB 2000

280 X2=XC+HANDLEN*SIN(CURANGLE)
290 Y2=YC-HANDLEN*COS(CURANGLE)*ASPECT

300 LINE (XC,YC)-(X2,Y2),15

310 T=APAGE
320 APAGE=VPAGE
330 VPAGE=T

340 SCREEN 9,,APAGE,VPAGE

350 NEXT F%
```

The page sequence now looks like this:

| Frame | Drawn on | Displayed after `SCREEN` |
|------:|:--------:|:------------------------:|
| 1 | Page 0 | Page 0 |
| 2 | Page 1 | Page 1 |
| 3 | Page 0 | Page 0 |
| ... | ... | ... |
| Final | Hidden page | Newly displayed page |

This is the canonical way to implement double buffering in GW-BASIC. Each frame is rendered entirely off-screen, the page variables are swapped, and then a single `SCREEN` statement makes the completed frame visible. Since there is no additional `SCREEN` after the loop, the last animation frame remains displayed until the next second arrives.

---

# you asked

message time: 2026-07-20 10:29:52

Please account for the seconds wrapping back to zero.

---

# chatgpt response

To keep the second hand moving **clockwise** across the minute boundary, you need to handle the wrap from **59 seconds (354°)** back to **0 seconds (0°)**.

The simplest approach is to detect when the new angle is numerically less than the previous one and add one full revolution before interpolating. After the animation, normalize the stored angle back into the range `[0, 2π)`.

Replace the existing wrap handling with the following:

```basic id="stuv9m"
190 GOSUB 1000
200 NEWANGLE=ANGLE

210 IF NEWANGLE<PREVANGLE THEN NEWANGLE=NEWANGLE+2*PI

...

360 NEXT F%

370 PREVANGLE=NEWANGLE
380 IF PREVANGLE>=2*PI THEN PREVANGLE=PREVANGLE-2*PI

390 GOTO 150
```

With this logic:

- 15 s → 16 s: interpolates from 90° to 96°.
- 58 s → 59 s: interpolates from 348° to 354°.
- **59 s → 0 s:** interpolates from 354° to **360°** (rather than backwards to 0°), and then `PREVANGLE` is normalized back to 0° for the next iteration.

Because `SIN` and `COS` are periodic with period $2\pi$, drawing the hand at 360° produces exactly the same position as 0°, so the normalization is mathematically invisible and the animation remains continuous.

---

# you asked

message time: 2026-07-20 13:22:18

It turns out something about using SCREEN to flip the pages causes flickering to still occur. Please replace the SCREEN statement in the inner loop with PCOPY to transfer the pixels from the active page to the visible page.

---

# chatgpt response

That's a good solution, and in fact it's how many DOS graphics programs avoided visible glitches.

On EGA/VGA, changing the visible page with `SCREEN` can cause a brief display disturbance on some hardware or emulators because you're changing the CRT controller's display start address. By contrast, `PCOPY` leaves the visible page unchanged and simply copies the completed image from the hidden page into the visible page in one operation. On real hardware, this is often less objectionable than page flipping.

The inner loop becomes:

```basic
220 FOR F%=0 TO FRAMES

230 U=F%/FRAMES
240 S=U*U*(3-2*U)
250 CURANGLE=PREVANGLE+(NEWANGLE-PREVANGLE)*S

260 CLS

270 GOSUB 2000

280 X2=XC+HANDLEN*SIN(CURANGLE)
290 Y2=YC-HANDLEN*COS(CURANGLE)*ASPECT

300 LINE (XC,YC)-(X2,Y2),15

310 PCOPY APAGE,VPAGE

350 NEXT F%
```

Since you're no longer swapping pages, the page variables can simply be initialized once:

```basic
90 APAGE=1
100 VPAGE=0
110 SCREEN 9,,APAGE,VPAGE
```

and the swapping code:

```basic
310 T=APAGE
320 APAGE=VPAGE
330 VPAGE=T
```

is no longer needed.

The program now works as follows:

- Page 1 is always the hidden drawing page.
- Page 0 is always the visible page.
- Each frame is drawn entirely on page 1.
- `PCOPY 1,0` copies the completed frame to the display.

This gives you the same flicker-free effect as double buffering while avoiding repeated changes to the displayed page.

One additional optimization is worth considering. Since `CLS` clears the entire hidden page every frame, you could instead erase only the previous second hand by drawing it in color 0 before drawing the new one in color 15. That would avoid redrawing the entire clock face every frame and greatly reduce the amount of work performed, which can noticeably improve animation speed on slower DOS-era machines.

---

# you asked

message time: 2026-07-20 13:24:22

Please add code to measure how quickly clock frames can be drawn and dynamically assign a value to FRAMES so that each tick completes in approximately 0.1 seconds.

---

# chatgpt response

That's an interesting idea, but there's one limitation in GW-BASIC: there is no timer with sufficient resolution to directly measure a 0.1-second interval. `TIME$` has only one-second resolution, and `TIMER` (on IBM GW-BASIC) has about 18.2 Hz resolution (≈54.9 ms), so trying to measure the time taken to draw a single frame is very inaccurate.

A practical way to calibrate is to measure **how many frames can be drawn in one second** during startup. Since you're already waiting on the system clock, you can use the transition between successive values of `TIME$` to delimit the test.

For example, after initializing the pages:

```basic
100 FRAMES=20

110 REM ----- CALIBRATE -----

120 T$=TIME$
130 IF TIME$=T$ THEN 130

140 START$=TIME$
150 COUNT%=0

160 CLS
170 GOSUB 2000
180 X2=XC
190 Y2=YC-HANDLEN*ASPECT
200 LINE (XC,YC)-(X2,Y2),15
210 PCOPY APAGE,VPAGE

220 COUNT%=COUNT%+1
230 IF TIME$=START$ THEN 160

240 FRAMES=COUNT%\10
250 IF FRAMES<1 THEN FRAMES=1
```

The idea is:

1. Wait for the beginning of a fresh second.
2. Repeatedly draw a representative frame and `PCOPY` it.
3. Count how many complete frames fit into one second.
4. Divide by ten so the animation lasts approximately **0.1 seconds**.

For example:

| Measured speed | Assigned `FRAMES` | Animation time |
|----------------|-------------------|----------------|
| 80 fps | 8 | 0.10 s |
| 150 fps | 15 | 0.10 s |
| 230 fps | 23 | 0.10 s |

I would make one further refinement, though. Since the animation draws the clock face every frame and uses floating-point `SIN`, `COS`, and cubic interpolation, the calibration should execute **the exact same drawing code** as the animation loop. Otherwise, the measured frame rate will be optimistic because the benchmark is doing less work than the real animation.

One way to accomplish this is to move the body of the animation loop into a subroutine, say `3000`, that draws one frame given a value of `CURANGLE`. Then:

- The calibration loop repeatedly sets `CURANGLE` to a fixed value and calls `GOSUB 3000`.
- The animation loop computes `CURANGLE` for each interpolated frame and also calls `GOSUB 3000`.

This guarantees that the measured frame rate closely matches the actual animation performance on whatever machine the program is running.

---

# you asked

message time: 2026-07-20 13:26:13

Please generate the full file, since this snippet has line numbers that conflict with the previous version.

---

# chatgpt response

One thing I noticed while putting this together: there is a subtle bug in the original design.

The program waits for the second to change **before** calculating the new angle. If the calibration routine takes one second (as intended), then `OLDT$` needs to be reset after calibration; otherwise the first pass through the main loop may immediately see a different time and skip the intended wait. I've included that fix below.

```basic
10 DEFDBL A-Z
20 PI=3.14159265358979#
30 ASPECT=352#/480#
40 XC=320
50 YC=175
60 RADIUS=140
70 HANDLEN=120
80 APAGE=1
90 VPAGE=0
100 SCREEN 9,,APAGE,VPAGE

110 REM ******** CALIBRATE FRAME RATE ********

120 T$=TIME$
130 IF TIME$=T$ THEN 130

140 START$=TIME$
150 COUNT%=0

160 CURANGLE=0
170 GOSUB 3000
180 COUNT%=COUNT%+1
190 IF TIME$=START$ THEN 160

200 FRAMES=COUNT%\10
210 IF FRAMES<1 THEN FRAMES=1

220 GOSUB 1000
230 PREVANGLE=ANGLE
240 OLDT$=TIME$

250 REM ******** MAIN LOOP ********

260 IF INKEY$<>"" THEN END

270 T$=TIME$
280 IF T$=OLDT$ THEN 260
290 OLDT$=T$

300 GOSUB 1000
310 NEWANGLE=ANGLE

320 IF NEWANGLE<PREVANGLE THEN NEWANGLE=NEWANGLE+2*PI

330 FOR F%=0 TO FRAMES

340 U=F%/FRAMES
350 S=U*U*(3-2*U)
360 CURANGLE=PREVANGLE+(NEWANGLE-PREVANGLE)*S

370 GOSUB 3000

380 NEXT F%

390 PREVANGLE=NEWANGLE
400 IF PREVANGLE>=2*PI THEN PREVANGLE=PREVANGLE-2*PI

410 GOTO 260

1000 REM ****************************
1010 REM CALCULATE CURRENT ANGLE
1020 REM ****************************

1030 T$=TIME$
1040 SEC=VAL(MID$(T$,7,2))
1050 ANGLE=SEC*PI/30#
1060 RETURN

2000 REM ****************************
2010 REM DRAW CLOCK FACE
2020 REM ****************************

2030 CIRCLE (XC,YC),RADIUS,7

2040 FOR I%=0 TO 59

2050 A=I%*PI/30#

2060 IF I% MOD 5=0 THEN R1=RADIUS-12 ELSE R1=RADIUS-5

2070 X1=XC+R1*SIN(A)
2080 Y1=YC-R1*COS(A)*ASPECT

2090 X2=XC+RADIUS*SIN(A)
2100 Y2=YC-RADIUS*COS(A)*ASPECT

2110 LINE (X1,Y1)-(X2,Y2),7

2120 NEXT I%

2130 RETURN

3000 REM ****************************
3010 REM DRAW ONE FRAME
3020 REM ****************************

3030 CLS

3040 GOSUB 2000

3050 X2=XC+HANDLEN*SIN(CURANGLE)
3060 Y2=YC-HANDLEN*COS(CURANGLE)*ASPECT

3070 LINE (XC,YC)-(X2,Y2),15

3080 PCOPY APAGE,VPAGE

3090 RETURN
```

One additional suggestion that I think would make this substantially faster is to replace the calibration's one-second `TIME$` measurement with a `TIMER`-based measurement if your version of GW-BASIC supports `TIMER`. On IBM GW-BASIC, `TIMER` advances at approximately 18.2 Hz (about 54.9 ms resolution). Although that's too coarse to time a single frame accurately, you could time, say, 50 or 100 frames in one batch and compute:

```basic
FRAMES = (100 * 0.1) / elapsed_seconds
```

That would let the calibration finish in a fraction of a second on faster machines instead of always consuming a full second at startup, while still producing a good estimate of the desired 0.1-second animation duration.