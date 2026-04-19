#!/bin/bash
# ╔══════════════════════════════╗
# ║  lib/colors.sh               ║
# ║  ANSI Color & Style Codes    ║
# ╚══════════════════════════════╝

# ─── TEXT STYLES ─────────────────────────────────────────────
R="\e[0m"     # Reset all styles
BD="\e[1m"    # Bold
DM="\e[2m"    # Dim

# ─── FOREGROUND COLORS ───────────────────────────────────────
FW="\e[97m"   # White
FB="\e[94m"   # Blue
FC="\e[96m"   # Cyan
FG="\e[92m"   # Green
FR="\e[91m"   # Red
FY="\e[93m"   # Yellow
FM="\e[95m"   # Magenta
FD="\e[90m"   # Dark gray

# ─── BACKGROUND COLORS ───────────────────────────────────────
BH="\e[48;5;17m"    # Header        (deep navy)
BN="\e[48;5;235m"   # Nav sidebar   (dark gray)
BP="\e[48;5;233m"   # File panel    (near black)
BS="\e[48;5;24m"    # Selected item (blue)
BF="\e[48;5;22m"    # Footer        (dark green)
BE="\e[48;5;88m"    # Error         (dark red)
BT="\e[48;5;236m"   # Toolbar       (medium gray)
BC="\e[48;5;234m"   # Clipboard hl  (slightly lighter)