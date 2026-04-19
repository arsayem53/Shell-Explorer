#!/bin/bash
# ╔══════════════════════════════╗
# ║  lib/nav.sh                  ║
# ║  Navigation, Load, Sort,     ║
# ║  Filter & Terminal Helpers   ║
# ╚══════════════════════════════╝

# ─── TERMINAL HELPERS ─────────────────────────────────────────
hide_cursor() { tput civis; }
show_cursor() { tput cnorm; }
goto()        { printf "\033[%d;%dH" $(($1+1)) $(($2+1)); }
rep()         { printf '%*s' "$2" '' | tr ' ' "$1"; }
pad()         { local s="$1" w="$2" l=${#1}
                [ $l -ge $w ] && printf '%s' "${s:0:$w}" \
                              || printf '%s%*s' "$s" $((w-l)) ''; }
trunc()       { local s="$1" m="$2"
                [ ${#s} -gt $m ] && echo "${s:0:$((m-2))}.." || echo "$s"; }

# ─── LOAD DIRECTORY ──────────────────────────────────────────
load_entries() {
    ENTRIES=()
    SELECTED=0
    SCROLL=0

    # Always show ".." unless we are at root
    [ "$CURRENT_DIR" != "/" ] && ENTRIES+=("..")

    # Read directory — folders first, then files
    while IFS= read -r e; do
        [[ "$e" == "." || "$e" == ".." ]] && continue
        ! $SHOW_HIDDEN && [[ "$e" == .* ]] && continue
        ENTRIES+=("$e")
    done < <(ls -1 --group-directories-first "$CURRENT_DIR" 2>/dev/null)

    apply_filter
    do_sort
}

# ─── FILTER ───────────────────────────────────────────────────
apply_filter() {
    FILTERED=()
    for e in "${ENTRIES[@]}"; do
        [ -z "$SEARCH" ] || echo "$e" | grep -qi "$SEARCH" \
            && FILTERED+=("$e")
    done
}

# ─── SORT ────────────────────────────────────────────────────
do_sort() {
    local has_dd=false
    [[ "${FILTERED[0]}" == ".." ]] && has_dd=true
    local start=0
    $has_dd && start=1

    case "$SORT_BY" in
        size)
            local tmp=()
            $has_dd && tmp+=("..")
            while IFS= read -r e; do tmp+=("$e"); done < <(
                for e in "${FILTERED[@]:$start}"; do
                    local s=0
                    [ -f "$CURRENT_DIR/$e" ] \
                        && s=$(stat -c%s "$CURRENT_DIR/$e" 2>/dev/null || echo 0)
                    echo "$s $e"
                done | sort -rn | awk '{print $2}')
            FILTERED=("${tmp[@]}")
            ;;
        date)
            local tmp=()
            $has_dd && tmp+=("..")
            while IFS= read -r e; do tmp+=("$e"); done < <(
                for e in "${FILTERED[@]:$start}"; do
                    local m
                    m=$(stat -c%Y "$CURRENT_DIR/$e" 2>/dev/null || echo 0)
                    echo "$m $e"
                done | sort -rn | awk '{print $2}')
            FILTERED=("${tmp[@]}")
            ;;
        # "name" is handled by ls --group-directories-first already
    esac
}

# ─── SCROLL ADJUST ────────────────────────────────────────────
adjust_scroll() {
    local cols=3
    [ "$VIEW_MODE" = "list" ] && cols=1

    local PANEL_H=$(( TH - 13 ))
    [ $PANEL_H -lt 3 ] && PANEL_H=3

    local row=$(( SELECTED / cols ))
    [ $row -lt $SCROLL ]                      && SCROLL=$row
    [ $row -ge $(( SCROLL + PANEL_H )) ]      && SCROLL=$(( row - PANEL_H + 1 ))
    [ $SCROLL -lt 0 ]                         && SCROLL=0
}

# ─── CURSOR MOVEMENT ─────────────────────────────────────────
nav_up() {
    local cols=3
    [ "$VIEW_MODE" = "list" ] && cols=1
    [ $SELECTED -ge $cols ] && SELECTED=$(( SELECTED - cols ))
    adjust_scroll
}

nav_down() {
    local cols=3
    [ "$VIEW_MODE" = "list" ] && cols=1
    [ $(( SELECTED + cols )) -lt ${#FILTERED[@]} ] \
        && SELECTED=$(( SELECTED + cols ))
    adjust_scroll
}

nav_left() {
    [ "$VIEW_MODE" = "grid" ] && [ $SELECTED -gt 0 ] \
        && SELECTED=$(( SELECTED - 1 ))
    adjust_scroll
}

nav_right() {
    [ "$VIEW_MODE" = "grid" ] \
        && [ $(( SELECTED + 1 )) -lt ${#FILTERED[@]} ] \
        && SELECTED=$(( SELECTED + 1 ))
    adjust_scroll
}

# ─── DIRECTORY NAVIGATION ────────────────────────────────────
go_to_dir() {
    local t="$1"
    [ -d "$t" ] || { setstatus "Not a directory: $t" err; return; }
    CURRENT_DIR="$t"
    SEARCH=""
    HISTORY+=("$t")
    load_entries
}

go_back() {
    [ ${#HISTORY[@]} -gt 1 ] || return
    unset 'HISTORY[-1]'
    CURRENT_DIR="${HISTORY[-1]}"
    SEARCH=""
    load_entries
}