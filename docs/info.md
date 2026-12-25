## How it works

The TPU is a chip that only plays Tetris. There is no program inside: the wires are the game.
The screen is 16 squares wide and 12 tall. A T piece falls, and when it lands it gets stamped
into the pile (one bit per square). When a row is all 1s, it clears and everything above drops down.

Designed by Cole, with an AI (Claude) helping write the code.

## How to test

Connect a VGA screen, run the clock at 25.175 MHz and press reset.

- ui[0]: move left
- ui[1]: move right
- ui[2]: spin

## External hardware

TinyVGA PMOD and a VGA screen. Three buttons.
