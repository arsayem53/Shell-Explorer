#!/bin/bash
# ╔══════════════════════════════════════════════════════════════╗
# ║         ShellExplorer v2.0                                   ║
# ║         A "This PC" Style File Manager for the Terminal      ║
# ║                                                              ║
# ║         OS Lab Project | Shell Programming Domain            ║
# ║                                                              ║
# ║  Usage:  ./main.sh                                           ║
# ║  Needs:  JetBrainsMono Nerd Font set in your terminal        ║
# ╚══════════════════════════════════════════════════════════════╝

# ─── FIND PROJECT ROOT ───────────────────────────────────────
# Works no matter where you call the script from
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ─── IMPORT MODULES ──────────────────────────────────────────
# Source each library file in order
source "$SCRIPT_DIR/lib/colors.sh"    # ANSI color variables
source "$SCRIPT_DIR/lib/state.sh"     # Global state + setstatus helpers
source "$SCRIPT_DIR/lib/icons.sh"     # get_icon() — Nerd Font mappings
source "$SCRIPT_DIR/lib/nav.sh"       # Navigation, load, sort, filter, helpers
source "$SCRIPT_DIR/lib/ui.sh"        # draw_all() — full screen renderer
source "$SCRIPT_DIR/lib/fileops.sh"   # All file operations

# ─── MAIN EVENT LOOP ─────────────────────────────────────────
main() {
    # Switch to alternate screen buffer (like vim — doesn't mess up terminal)
    tput smcup
    hide_cursor

    # On exit (Ctrl+C, kill, or Q): restore terminal to normal state
    trap 'show_cursor; tput rmcup; tput reset
          echo -e "\n\e[96m\e[1m  Bye! \e[0m\n"
          exit 0' INT TERM EXIT

    # Initial load and draw
    load_entries
    draw_all

    # ── KEY INPUT LOOP ────────────────────────────────────────
    while true; do
        local key k2 k3
        IFS= read -r -s -n1 key

        case "$key" in

            # ── ESCAPE / ARROW KEYS ───────────────────────────
            # Arrow keys send 3-byte sequences: ESC [ A/B/C/D
            $'\x1b')
                read -r -s -n1 -t 0.05 k2
                if [ "$k2" = "[" ]; then
                    read -r -s -n1 -t 0.05 k3
                    case "$k3" in
                        A) nav_up    ;;   # Up arrow
                        B) nav_down  ;;   # Down arrow
                        C) nav_right ;;   # Right arrow
                        D) nav_left  ;;   # Left arrow
                        H) go_to_dir "$HOME" ;;  # Home key
                    esac
                elif [ -z "$k2" ]; then
                    # Plain ESC = clear search filter
                    SEARCH=""; SELECTED=0; SCROLL=0
                    apply_filter; do_sort
                    setstatus "Search cleared"
                fi
                ;;

            # ── ENTER ─────────────────────────────────────────
            '') do_open ;;

            # ── BACKSPACE — go back ───────────────────────────
            $'\x7f') go_back ;;

            # ── TAB — toggle grid/list view ───────────────────
            $'\t')
                [ "$VIEW_MODE" = "grid" ] \
                    && VIEW_MODE="list" || VIEW_MODE="grid"
                SCROLL=0
                setstatus "View: $VIEW_MODE"
                ;;

            # ── QUIT ──────────────────────────────────────────
            'q'|'Q') kill -INT $$ ;;

            # ── FILE OPERATIONS ───────────────────────────────
            'c'|'C') do_copy          ;;
            'x'|'X') do_cut           ;;
            'v'|'V') do_paste         ;;
            'd'|'D') do_delete        ;;
            'r'|'R') do_rename        ;;
            'n'|'N') do_new           ;;
            'i'|'I') do_properties    ;;

            # ── SEARCH ────────────────────────────────────────
            '/') do_search            ;;
            '?') do_content_search    ;;

            # ── NAVIGATION SHORTCUTS ──────────────────────────
            'h'|'H') go_to_dir "$HOME" ;;
            'b'|'B') go_back           ;;
            'a'|'A') do_address_bar    ;;

            # ── VIEW ──────────────────────────────────────────
            'g'|'G') VIEW_MODE="grid"; SCROLL=0; setstatus "Grid view"  ;;
            'l'|'L') VIEW_MODE="list"; SCROLL=0; setstatus "List view"  ;;

            # ── SORT ──────────────────────────────────────────
            's'|'S')
                case "$SORT_BY" in
                    name) SORT_BY="size" ;;
                    size) SORT_BY="date" ;;
                    date) SORT_BY="name" ;;
                esac
                do_sort
                setstatus "Sort: $SORT_BY"
                ;;

            # ── TOGGLE HIDDEN FILES ───────────────────────────
            '.')
                $SHOW_HIDDEN && SHOW_HIDDEN=false || SHOW_HIDDEN=true
                load_entries
                setstatus "Hidden files: $SHOW_HIDDEN"
                ;;

            # ── VIM-STYLE NAVIGATION ──────────────────────────
            'k') nav_up   ;;
            'j') nav_down ;;

        esac

        # Redraw the screen after every keypress
        draw_all

    done
}

# ─── START ───────────────────────────────────────────────────
main