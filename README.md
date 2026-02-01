# EE314 – FPGA-Based 2-Player Fighting Game

## Overview
This repository contains the **EE314 Digital Circuits Laboratory term project**, an FPGA-based **2-player fighting game** implemented entirely in **Verilog HDL**.  
The game is displayed on a **VGA monitor**, supports both **single-player (AI bot)** and **two-player** modes, and demonstrates core digital design principles such as **Finite State Machines (FSMs)**, **synchronous system design**, **VGA timing**, and **modular hardware architecture**.

The project is inspired by the minimalist fighting game **FOOTSIES** and was developed as a complete **real-time digital system on FPGA**.

<p align="center">
  <img src="images/game.gif" width="800">
</p>

---

## Features
- 🎮 Two-player and single-player (AI bot) modes  
- 🧠 FSM-based character control (movement, attacks, stun states)  
- 🎲 LFSR-based pseudo-random AI opponent  
- 🖥️ VGA output at **640×480 @ 60 Hz**  
- 💥 Hitbox / hurtbox collision detection  
- ⏱️ On-screen match timer  
- ❤️ LED-based health indicators  
- ⌨️ FPGA buttons and external keypad input  

---

## System Architecture

### High-Level Block Diagram
<p align="center">
  <img src="images/block_diagram.png" width="800">
</p>

The system is designed using a **fully synchronous and modular architecture**.  
All major components are connected through a **top-level module** that coordinates game logic, VGA rendering, and I/O while maintaining strict timing constraints.

---

## Game Logic and Finite State Machines

### Player FSM
Each player is controlled by a **Finite State Machine (FSM)** that governs:
- Idle and movement states  
- Attack startup, active, and recovery phases  
- Hitstun and blockstun conditions  

<p align="center">
  <img src="images/state_diagram.png" width="650">
</p>

Game state updates occur **once per VGA frame (60 Hz)** to ensure consistent gameplay timing and fairness.

---

## Input Interface

- **Player 1:** DE1-SoC onboard push buttons  
- **Player 2:** External keypad connected via GPIO  
- **Single-player mode:** AI-generated inputs  

<p align="center">
  <img src="images/keypad.jpg" width="350">
</p>

A dedicated input module handles **keypad scanning, debouncing, and decoding**, ensuring reliable and responsive controls.

---

## Single-Player AI Bot

In single-player mode, the second player is controlled by a **hardware-based AI** implemented using a **16-bit Linear Feedback Shift Register (LFSR)**.

Key characteristics:
- Pseudo-random but repeatable behavior  
- Hardware-only implementation  
- Generates movement and attack decisions  
- Fully synthesizable and clock-driven  

---

## VGA Output System

- **Resolution:** 640 × 480  
- **Refresh Rate:** 60 Hz  
- **Pixel Clock:** 25 MHz  

The VGA subsystem renders:
- Player sprites  
- Attack hitboxes  
- User interface elements  
- Menu and game-over screens  

---

## Hit Detection and Collision Logic

Collision detection is performed by comparing:
- Attacker **hitbox** coordinates  
- Defender **hurtbox** coordinates  

The system correctly detects:
- Successful hits  
- Blocked attacks  
- Simultaneous attack interactions  

<p align="center">
  <img src="images/hitboxes.png" width="600">
</p>

---

## Game Flow and User Interface

### Menu System
- Game mode selection (1P / 2P)  
- Input confirmation  
- Countdown before match start  

<p align="center">
  <img src="images/menu.gif" width="600">
</p>

### In-Game Indicators
- Health displayed using onboard LEDs  
- Match timer rendered on VGA  
- Status messages such as **GAME OVER**  

<p align="center">
  <img src="images/game.jpg" width="600">
</p>

<p align="center">
  <img src="images/game_over.png" width="600">
</p>

---

## Clocking and Timing

| Clock | Function |
|------|----------|
| 50 MHz | Master FPGA clock |
| 25 MHz | VGA pixel clock |
| 60 Hz | Game logic update |

Clock dividers are used to synchronize **game logic updates** with **VGA frame timing**, ensuring stable rendering and deterministic behavior.

---

## Results
- Fully functional FPGA-based fighting game  
- Stable VGA output with smooth animations  
- Responsive and reliable controls  
- Deterministic yet challenging AI opponent  
- Clean, modular Verilog design  

---

## Technologies Used
- Verilog HDL  
- **DE1-SoC FPGA development board**  
- VGA interface  
- Finite State Machines  
- Linear Feedback Shift Registers (LFSR)  
- Digital system design  

---

## Authors
- **Anar Abdullayev**  
- Oğuzhan Aktaş  
- Emir Yusuf Özen  

Middle East Technical University  
EE314 – Digital Circuits Laboratory
