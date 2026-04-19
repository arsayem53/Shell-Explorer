#!/bin/bash
# ╔══════════════════════════════╗
# ║  lib/state.sh                ║
# ║  Global Application State    ║
# ╚══════════════════════════════╝

# ─── CURRENT SESSION ─────────────────────────────────────────
CURRENT_DIR="$HOME"       # Directory currently open
SELECTED=0                # Index of highlighted file
SCROLL=0                  # How many rows scrolled down
HISTORY=("$HOME")         # Navigation history stack

# ─── CLIPBOARD ───────────────────────────────────────────────
CLIPBOARD=""              # Full path of copied/cut file
CLIP_OP=""                # "copy" or "cut"

# ─── SEARCH & VIEW ───────────────────────────────────────────
SEARCH=""                 # Active name filter text
VIEW_MODE="grid"          # "grid" (3 cols) or "list" (detailed)
SORT_BY="name"            # "name", "size", or "date"
SHOW_HIDDEN=false         # Show dotfiles?

# ─── STATUS BAR ──────────────────────────────────────────────
STATUS_MSG=""             # Message shown in footer
STATUS_TYPE="ok"          # "ok", "err", or "info"

# ─── FILE LISTS ──────────────────────────────────────────────
declare -a ENTRIES        # All files in current directory
declare -a FILTERED       # Entries after applying search filter

# ─── TERMINAL SIZE ───────────────────────────────────────────
TW=$(tput cols)           # Terminal width
TH=$(tput lines)          # Terminal height
NAV_W=22                  # Left sidebar width

# ─── OPTIONAL FEATURES ───────────────────────────────────────
ZENITY_OK=false
command -v zenity &>/dev/null && ZENITY_OK=true

# ─── STATUS HELPERS ──────────────────────────────────────────
setstatus()   { STATUS_MSG="$1"; STATUS_TYPE="${2:-ok}"; }
clearstatus() { STATUS_MSG=""; STATUS_TYPE="ok"; }