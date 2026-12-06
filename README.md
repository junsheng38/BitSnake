# BitSnake — FPGA Snake Game (Verilog)

A Snake game on an FPGA with dual PMOD OLED displays — gameplay
screen + a live difficulty HUD. Built for EE2026 on [Basys 3].

## Features
- Full game FSM: menu, play, pause, game-over, win
- Per-pixel OLED rendering (snake, food, poison, animations)
- Bitmap font text rendering via a font ROM
- 6 difficulty modifiers + selectable snake skins (switches)
- Button debouncing + edge detection

## Hardware
- [Basys 3] FPGA board, 2× PMOD RGB OLED (96×64)

## Notes
Group project, developed with AI assistance. The low-level OLED
SPI driver (Oled_Display.v) is adapted from Joel Holdsworth's
BSD-licensed work — original copyright header retained in that file.

## Build
Open in Vivado, add sources + the .xdc constraints, generate
bitstream, program the board.
