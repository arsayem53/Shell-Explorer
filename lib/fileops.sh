#!/bin/bash
# ╔══════════════════════════════╗
# ║  lib/fileops.sh              ║
# ║  File Operations:            ║
# ║  Open, Copy, Cut, Paste,     ║
# ║  Delete, Rename, New,        ║
# ║  Properties, Search          ║
# ╚══════════════════════════════╝

# ─── INPUT DIALOGS ───────────────────────────────────────────
ask_input() {
    local prompt="$1" default="$2" result
    if $ZENITY_OK; then
        result=$(zenity --entry \
            --title="ShellExplorer" \
            --text="$prompt" \
            --entry-text="$default" 2>/dev/null)
    else
        show_cursor
        goto $(( TH-2 )) $((NAV_W+2))
        echo -ne "${BT}${FC}${BD} $prompt: ${R}"
        read -r result
        hide_cursor
    fi
    echo "$result"
}

ask_confirm() {
    local msg="$1"
    if $ZENITY_OK; then
        zenity --question \
            --title="ShellExplorer" \
            --text="$msg" 2>/dev/null
        return $?
    else
        show_cursor
        goto $(( TH-2 )) $((NAV_W+2))
        echo -ne "${BE}${FW}${BD} $msg [y/N]: ${R}"
        local a
        read -r -n1 a
        hide_cursor
        [[ "$a" =~ ^[Yy]$ ]]
    fi
}

show_info_dialog() {
    local title="$1" msg="$2"
    if $ZENITY_OK; then
        zenity --info \
            --title="$title" \
            --text="$msg" \
            --width=460 2>/dev/null
    else
        tput clear
        echo -e "\n${FC}${BD}  $title${R}\n\n$msg\n\n${FD}  Press any key...${R}"
        show_cursor
        read -r -n1
        hide_cursor
    fi
}

# ─── OPEN ────────────────────────────────────────────────────
do_open() {
    [ ${#FILTERED[@]} -eq 0 ] && return
    local n="${FILTERED[$SELECTED]}"
    local p="$CURRENT_DIR/$n"

    [ "$n" = ".." ]  && go_to_dir "$(dirname "$CURRENT_DIR")" && return
    [ -d "$p" ]      && go_to_dir "$p" && return

    setstatus "Cannot preview '$n' — open with external app" info
}

# ─── COPY ────────────────────────────────────────────────────
do_copy() {
    [ ${#FILTERED[@]} -eq 0 ] && return
    local n="${FILTERED[$SELECTED]}"
    [ "$n" = ".." ] && return
    CLIPBOARD="$CURRENT_DIR/$n"
    CLIP_OP="copy"
    setstatus "Copied: $n"
}

# ─── CUT ─────────────────────────────────────────────────────
do_cut() {
    [ ${#FILTERED[@]} -eq 0 ] && return
    local n="${FILTERED[$SELECTED]}"
    [ "$n" = ".." ] && return
    CLIPBOARD="$CURRENT_DIR/$n"
    CLIP_OP="cut"
    setstatus "Cut: $n"
}

# ─── PASTE ───────────────────────────────────────────────────
do_paste() {
    [ -z "$CLIPBOARD" ] && setstatus "Clipboard is empty" err && return

    local bn; bn=$(basename "$CLIPBOARD")
    local dest="$CURRENT_DIR/$bn"

    [ "$CLIPBOARD" = "$dest" ] \
        && setstatus "Source and destination are the same" err && return

    if [ "$CLIP_OP" = "copy" ]; then
        { [ -d "$CLIPBOARD" ] \
            && cp -r "$CLIPBOARD" "$dest" \
            || cp "$CLIPBOARD" "$dest"; } \
            && setstatus "Pasted: $bn" \
            || setstatus "Paste failed" err
    else
        mv "$CLIPBOARD" "$dest" \
            && setstatus "Moved: $bn" \
            || setstatus "Move failed" err
        CLIPBOARD=""
        CLIP_OP=""
    fi

    load_entries
}

# ─── DELETE ──────────────────────────────────────────────────
do_delete() {
    [ ${#FILTERED[@]} -eq 0 ] && return
    local n="${FILTERED[$SELECTED]}"
    [ "$n" = ".." ] && setstatus "Cannot delete parent directory" err && return

    local p="$CURRENT_DIR/$n"
    ask_confirm "Delete '$n'? This cannot be undone." \
        || { setstatus "Delete cancelled" info; return; }

    { [ -d "$p" ] && rm -rf "$p" || rm -f "$p"; } \
        && setstatus "Deleted: $n" \
        || setstatus "Delete failed (check permissions)" err

    # Keep selection in bounds
    [ $SELECTED -ge ${#FILTERED[@]} ] \
        && SELECTED=$(( ${#FILTERED[@]} - 1 ))
    [ $SELECTED -lt 0 ] && SELECTED=0

    load_entries
}

# ─── RENAME ──────────────────────────────────────────────────
do_rename() {
    [ ${#FILTERED[@]} -eq 0 ] && return
    local n="${FILTERED[$SELECTED]}"
    [ "$n" = ".." ] && return

    local nn; nn=$(ask_input "Rename '$n' to" "$n")
    [ -z "$nn" ] || [ "$nn" = "$n" ] && return

    mv "$CURRENT_DIR/$n" "$CURRENT_DIR/$nn" \
        && setstatus "Renamed: $n → $nn" \
        || setstatus "Rename failed" err

    load_entries
}

# ─── NEW FILE / FOLDER ────────────────────────────────────────
do_new() {
    local choice="File"

    if $ZENITY_OK; then
        choice=$(zenity --list \
            --title="Create New" \
            --column="Type" \
            "File" "Folder" \
            --height=200 --width=240 2>/dev/null)
    else
        show_cursor
        goto $(( TH-2 )) $((NAV_W+2))
        echo -ne "${BT}${FC}${BD} Create [F]ile or [D]irectory? ${R}"
        local ch; read -r -n1 ch
        hide_cursor
        [[ "$ch" =~ [dD] ]] && choice="Folder" || choice="File"
    fi

    case "$choice" in
        File|file)
            local fn; fn=$(ask_input "New file name" "")
            [ -z "$fn" ] && return
            touch "$CURRENT_DIR/$fn" \
                && setstatus "Created file: $fn" \
                || setstatus "Failed to create file" err
            ;;
        Folder|folder)
            local dn; dn=$(ask_input "New folder name" "")
            [ -z "$dn" ] && return
            mkdir -p "$CURRENT_DIR/$dn" \
                && setstatus "Created folder: $dn" \
                || setstatus "Failed to create folder" err
            ;;
    esac

    load_entries
}

# ─── PROPERTIES ──────────────────────────────────────────────
do_properties() {
    [ ${#FILTERED[@]} -eq 0 ] && return
    local n="${FILTERED[$SELECTED]}"
    local p="$CURRENT_DIR/$n"
    [ "$n" = ".." ] && p="$(dirname "$CURRENT_DIR")"

    local sz;    sz=$(du -sh "$p" 2>/dev/null | awk '{print $1}')
    local perm;  perm=$(stat -c "%A (%a)" "$p" 2>/dev/null)
    local owner; owner=$(stat -c "%U : %G" "$p" 2>/dev/null)
    local mtime; mtime=$(stat -c "%y" "$p" 2>/dev/null | cut -c1-19)
    local atime; atime=$(stat -c "%x" "$p" 2>/dev/null | cut -c1-19)
    local ftype; ftype=$(file -b "$p" 2>/dev/null | cut -c1-55)
    local inode; inode=$(stat -c "%i" "$p" 2>/dev/null)
    local links; links=$(stat -c "%h" "$p" 2>/dev/null)

    local extra=""
    if [ -d "$p" ]; then
        local cnt dirs files
        cnt=$(find "$p"   -maxdepth 1 2>/dev/null | tail -n+2 | wc -l)
        dirs=$(find "$p"  -maxdepth 1 -type d 2>/dev/null | tail -n+2 | wc -l)
        files=$(find "$p" -maxdepth 1 -type f 2>/dev/null | wc -l)
        extra="Contents   : $cnt items ($dirs dirs, $files files)"
    fi

    show_info_dialog "Properties: $n" \
"Name       : $n
Path       : $p
Type       : $ftype
Size       : $sz
Owner      : $owner
Permissions: $perm
Inode      : $inode  |  Hard Links: $links
Modified   : $mtime
Accessed   : $atime
$extra"
}

# ─── SEARCH BY NAME ──────────────────────────────────────────
do_search() {
    local t; t=$(ask_input "Filter by name" "$SEARCH")
    SEARCH="$t"
    SELECTED=0
    SCROLL=0
    apply_filter
    do_sort
    [ -n "$SEARCH" ] \
        && setstatus "Filter: \"$SEARCH\" — ${#FILTERED[@]} results" info \
        || setstatus "Filter cleared"
}

# ─── SEARCH FILE CONTENTS ────────────────────────────────────
do_content_search() {
    local t; t=$(ask_input "Search file contents (grep)" "")
    [ -z "$t" ] && return

    setstatus "Searching for: $t ..." info
    draw_all

    local results=()
    while IFS= read -r f; do
        results+=("$(basename "$f")")
    done < <(grep -ril "$t" "$CURRENT_DIR" 2>/dev/null | head -50)

    if [ ${#results[@]} -eq 0 ]; then
        show_info_dialog "Content Search" "No files found containing:\n$t"
    else
        show_info_dialog \
            "Files containing '$t' (${#results[@]} found)" \
            "$(printf '%s\n' "${results[@]}")"
    fi

    clearstatus
}

# ─── GO TO ADDRESS ────────────────────────────────────────────
do_address_bar() {
    local d; d=$(ask_input "Go to path" "$CURRENT_DIR")
    [ -z "$d" ] && return
    d="${d/#\~/$HOME}"
    go_to_dir "$d"
}