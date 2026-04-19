#!/bin/bash
# ╔══════════════════════════════╗
# ║  lib/ui.sh                   ║
# ║  UI Renderer                 ║
# ║  Draws the full screen:      ║
# ║  Header, Sidebar, Files,     ║
# ║  Info bar, Footer            ║
# ╚══════════════════════════════╝

# ─── DRIVE USAGE BAR ─────────────────────────────────────────
# Draws a colored ████░░░░ bar based on disk % used
drive_bar() {
    local pct=$1 bw=14
    local filled=$(( bw * pct / 100 ))
    [ $filled -gt $bw ] && filled=$bw
    local empty=$(( bw - filled ))

    # Color: green < 70%, yellow 70-89%, red 90%+
    local col
    [ $pct -ge 90 ] && col=$FR || { [ $pct -ge 70 ] && col=$FY || col=$FG; }

    local b="${BD}${col}"
    for ((i=0; i<filled; i++)); do b+="█"; done
    b+="${DM}${FD}"
    for ((i=0; i<empty; i++));  do b+="░"; done
    echo -ne "${b}${R}"
}

# ─── MAIN DRAW FUNCTION ──────────────────────────────────────
# Captures all output into $_out then prints atomically
# This prevents flickering on each keypress
draw_all() {
    TW=$(tput cols)
    TH=$(tput lines)
    local PANEL_W=$(( TW - NAV_W - 3 ))
    local PANEL_H=$(( TH - 13 ))
    [ $PANEL_H -lt 3 ] && PANEL_H=3

    local _out
    _out=$(

    # ════════════════════════════════════════════
    # HEADER  (rows 0–2)
    # ════════════════════════════════════════════
    goto 0 0
    echo -ne "${BH}${FW}${BD}$(rep ' ' $TW)${R}"

    goto 1 0
    local pdisp; pdisp=$(echo "$CURRENT_DIR" | sed "s|$HOME|~|")
    local clip_info=""
    [ -n "$CLIPBOARD" ] \
        && clip_info="  ${FY} $(basename "$CLIPBOARD")(${CLIP_OP})${R}${BH}"
    echo -ne "${BH}${FW}${BD}   ShellExplorer${R}${BH}${FD}  \xe2\x80\xba  ${FC}${BD}${pdisp}${R}${BH}$(printf '%b' "$clip_info")$(rep ' ' 5)${R}"

    goto 2 0
    echo -ne "${BH}${FD}$(rep '─' $TW)${R}"

    # Address bar
    goto 3 0
    echo -ne "${BT}${FD}  ${FC}${BD}$(pad "$pdisp" $((TW-6)))${R}"

    # ════════════════════════════════════════════
    # LEFT SIDEBAR  (rows 4+)
    # ════════════════════════════════════════════
    goto 4 0
    echo -ne "${BN}${FC}${BD}$(pad ' Quick Access' $((NAV_W+1)))${R}"

    local nav_labels=(
        "  This PC"
        "  Home"
        "  Desktop"
        "  Documents"
        "  Downloads"
        "  Pictures"
        "  Music"
        "  Videos"
    )
    local nav_paths=(
        "/"
        "$HOME"
        "$HOME/Desktop"
        "$HOME/Documents"
        "$HOME/Downloads"
        "$HOME/Pictures"
        "$HOME/Music"
        "$HOME/Videos"
    )

    for i in "${!nav_labels[@]}"; do
        goto $(( 5 + i )) 0
        if [[ "$CURRENT_DIR" == "${nav_paths[$i]}" ]]; then
            echo -ne "${BS}${FW}${BD}$(pad " ${nav_labels[$i]}" $((NAV_W+1)))${R}"
        else
            echo -ne "${BN}${FD}$(pad " ${nav_labels[$i]}" $((NAV_W+1)))${R}"
        fi
    done

    # Drives section
    local dr=$(( 5 + ${#nav_labels[@]} ))
    goto $dr 0
    echo -ne "${BN}${FY}${BD}$(pad '  Drives' $((NAV_W+1)))${R}"
    dr=$(( dr + 1 ))

    while IFS= read -r line; do
        [ -z "$line" ] && continue
        local mnt sz used pct
        mnt=$(echo "$line"  | awk '{print $1}')
        sz=$(echo "$line"   | awk '{print $2}')
        used=$(echo "$line" | awk '{print $3}')
        pct=$(echo "$line"  | awk '{print $5}' | tr -d '%')
        [ -z "$pct" ] && pct=0

        local sm; sm=$(echo "$mnt" | sed 's|/media/[^/]*/||' | cut -c1-9)
        goto $dr 0
        echo -ne "${BN}${FW}$(pad " $sm $used/$sz" $((NAV_W+1)))${R}"
        dr=$(( dr + 1 ))

        goto $dr 0
        echo -ne "${BN} "
        drive_bar "$pct"
        echo -ne " ${FD}${pct}%%${R}$(rep ' ' 3)${R}"
        dr=$(( dr + 1 ))
    done < <(df -h --output=target,size,used,avail,pcent 2>/dev/null \
             | grep -E "^(/|/home|/media|/mnt)" | head -3)

    # Fill remaining sidebar rows with background
    for (( r=dr; r<=TH-3; r++ )); do
        goto $r 0
        echo -ne "${BN}$(rep ' ' $((NAV_W+1)))${R}"
    done

    # ════════════════════════════════════════════
    # TOOLBAR  (row 4, right side)
    # ════════════════════════════════════════════
    goto 4 $((NAV_W+2))
    echo -ne "${BT}${FD}$(pad " [N]ew [C]opy [X]Cut [V]Paste [D]Del [R]Ren [I]Info [/]Name [?]Content [.]Hidden [S]Sort [Q]Quit" $PANEL_W)${R}"

    # ════════════════════════════════════════════
    # FILE PANEL
    # ════════════════════════════════════════════
    local total=${#FILTERED[@]}
    local cols=3
    [ "$VIEW_MODE" = "list" ] && cols=1
    local col_w=$(( PANEL_W / cols ))
    local file_start=5

    # List view header row
    if [ "$VIEW_MODE" = "list" ]; then
        goto 5 $((NAV_W+2))
        echo -ne "${BT}${FD}${BD}$(printf '  %-36s %-8s %-10s %-16s' \
            'Name' 'Size' 'Type' 'Modified')${R}$(rep ' ' 5)${R}"
        file_start=6
    fi

    for (( row=0; row<PANEL_H; row++ )); do
        goto $(( file_start + row )) $((NAV_W+2))
        local line=""

        for (( col=0; col<cols; col++ )); do
            local idx=$(( (SCROLL + row) * cols + col ))

            if [ $idx -lt $total ]; then
                local name="${FILTERED[$idx]}"
                local fp="$CURRENT_DIR/${FILTERED[$idx]}"
                local icon; icon=$(get_icon "$name")

                # Pick style for this entry
                local sty=""
                if   [ "$idx" -eq "$SELECTED" ];           then sty="${BS}${FW}${BD}"
                elif [ "$fp" = "$CLIPBOARD" ];             then sty="${BC}${FY}${BD}"
                elif [ -d "$fp" ] || [ "$name" = ".." ];   then sty="${FB}${BD}"
                elif [ -L "$fp" ];                         then sty="${FC}"
                elif [ -x "$fp" ];                         then sty="${FG}"
                else                                            sty="${FW}"
                fi

                if [ "$VIEW_MODE" = "list" ]; then
                    local sz="-"
                    [ -f "$fp" ] && sz=$(du -sh "$fp" 2>/dev/null | awk '{print $1}')
                    [ -d "$fp" ] && sz="<DIR>"
                    local ft; ft=$(stat -c "%F" "$fp" 2>/dev/null | cut -c1-10)
                    local mt; mt=$(stat -c "%y" "$fp" 2>/dev/null | cut -c1-16)
                    local dn; dn=$(trunc "$name" 34)
                    line+="${sty}$(printf ' %s %-34s %-8s %-10s %-16s' \
                        "$icon" "$dn" "$sz" "$ft" "$mt")${R}"
                else
                    local dn; dn=$(trunc "$name" $((col_w-6)))
                    line+="${sty} ${icon} $(pad "$dn" $((col_w-5)))${R}"
                fi
            else
                line+="$(rep ' ' $col_w)"
            fi
        done

        echo -ne "${BP}${line}${R}"
        # Fill remaining width
        local leftover=$(( PANEL_W - cols * col_w ))
        [ $leftover -gt 0 ] && echo -ne "${BP}$(rep ' ' $leftover)${R}"
    done

    # ════════════════════════════════════════════
    # INFO BAR  (selected file details)
    # ════════════════════════════════════════════
    local ir=$(( TH - 7 ))
    goto $ir $((NAV_W+2))
    echo -ne "${BT}${FD}$(rep '─' $PANEL_W)${R}"

    goto $(( ir+1 )) $((NAV_W+2))
    local info_line=""
    if [ $total -gt 0 ] && [ "${FILTERED[$SELECTED]+_}" ]; then
        local sel="${FILTERED[$SELECTED]}"
        local sp="$CURRENT_DIR/$sel"
        if [ -d "$sp" ] || [ "$sel" = ".." ]; then
            local cnt; cnt=$(ls "$sp" 2>/dev/null | wc -l)
            info_line="${FC}${BD} $sel${R}  ${FD}${cnt} items${R}"
        else
            local sz; sz=$(du -sh "$sp" 2>/dev/null | awk '{print $1}')
            local perm; perm=$(stat -c "%A" "$sp" 2>/dev/null)
            local mt; mt=$(stat -c "%y" "$sp" 2>/dev/null | cut -c1-16)
            info_line="${FW}${BD} $sel${R}  ${FD}Size:${FY}$sz${R}  ${FM}$perm${R}  ${FD}$mt${R}"
        fi
    fi
    echo -ne "${BP} $(printf '%b' "$info_line")$(rep ' ' 5)${R}"

    goto $(( ir+2 )) $((NAV_W+2))
    local vm_lbl; [ "$VIEW_MODE" = "grid" ] && vm_lbl="Grid" || vm_lbl="List"
    local srch_info=""
    [ -n "$SEARCH" ] && srch_info="${FY}\"$SEARCH\" ${R}"
    echo -ne "${BT} ${FD}${total} items${R}  ${srch_info}${FD}View:${FC}$vm_lbl${R}  ${FD}Sort:${FY}$SORT_BY${R}  ${FD}Hidden:$($SHOW_HIDDEN && echo "${FG}ON" || echo "${FR}OFF")${R}$(rep ' ' 10)${R}"

    # ════════════════════════════════════════════
    # STATUS & FOOTER
    # ════════════════════════════════════════════
    goto $(( TH-2 )) 0
    local st_line
    if [ -n "$STATUS_MSG" ]; then
        [ "$STATUS_TYPE" = "err" ] \
            && st_line="${FR}${BD} $STATUS_MSG${R}${BF}" \
            || st_line="${FG}${BD} $STATUS_MSG${R}${BF}"
    else
        st_line="${FD}Ready — ShellExplorer v2.0${R}${BF}"
    fi
    echo -ne "${BF}$(printf '%b' " $st_line")$(rep ' ' 5)${R}"

    goto $(( TH-1 )) 0
    echo -ne "${BH}${FD} ↑↓←→:Nav  Enter:Open  Bksp:Back  Tab:ToggleView  G:Grid  L:List  A:GoTo  Q:Quit $(rep ' ' 3)${R}"

    ) # end of output capture

    # Print everything at once — no flicker!
    printf '\033[H%s' "$_out"
}