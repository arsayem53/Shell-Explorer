#!/bin/bash
# ╔══════════════════════════════╗
# ║  lib/icons.sh                ║
# ║  Nerd Font Icon Mappings     ║
# ║  Requires: JetBrainsMono     ║
# ║  Nerd Font in terminal       ║
# ╚══════════════════════════════╝

get_icon() {
    local name="$1"
    local p="$CURRENT_DIR/$1"

    # ── SYMLINKS ──────────────────────────────────────────────
    [ -L "$p" ] && printf '\uf0c1 ' && return   #  symlink

    # ── DIRECTORIES ──────────────────────────────────────────
    if [ -d "$p" ] || [ "$name" = ".." ]; then
        case "${name,,}" in
            ..)          printf '\uf062 ' ;;   #  go up
            documents)   printf '\uf718 ' ;;   #  documents
            downloads)   printf '\uf019 ' ;;   #  download
            pictures)    printf '\uf03e ' ;;   #  image
            music)       printf '\uf001 ' ;;   #  music
            videos)      printf '\uf03d ' ;;   #  video
            desktop)     printf '\uf108 ' ;;   #  desktop
            .*)          printf '\uf023 ' ;;   #  lock (hidden dir)
            *)           printf '\ue5ff ' ;;   #  generic folder
        esac
        return
    fi

    # ── FILES BY EXTENSION ────────────────────────────────────
    case "${name##*.}" in
        # Scripts & Shell
        sh|bash|zsh)               printf '\uf489 ' ;;   #  terminal

        # Documents
        txt|log)                   printf '\uf15c ' ;;   #  text
        md)                        printf '\uf48a ' ;;   #  markdown
        pdf)                       printf '\uf1c1 ' ;;   #  pdf
        doc|docx)                  printf '\uf1c2 ' ;;   #  word
        xls|xlsx|csv)              printf '\uf1c3 ' ;;   #  spreadsheet
        ppt|pptx)                  printf '\uf1c4 ' ;;   #  presentation

        # Media
        jpg|jpeg|png|gif|bmp|svg|webp) printf '\uf1c5 ' ;; #  image
        mp3|wav|ogg|flac)          printf '\uf1c7 ' ;;   #  audio
        mp4|mkv|avi|mov)           printf '\uf1c8 ' ;;   #  video

        # Archives
        zip|tar|gz|xz|7z|rar|bz2) printf '\uf1c6 ' ;;   #  archive

        # Code
        py)                        printf '\ue606 ' ;;   #  python
        c|cpp|h)                   printf '\ue61e ' ;;   #  c/c++
        js|ts|jsx|tsx)             printf '\ue74e ' ;;   #  javascript
        html)                      printf '\uf13b ' ;;   #  html
        css)                       printf '\ue749 ' ;;   #  css
        json|yaml|yml|toml)        printf '\ue60b ' ;;   #  config
        xml)                       printf '\uf05c ' ;;   #  xml
        rs)                        printf '\ue7a8 ' ;;   #  rust
        go)                        printf '\ue627 ' ;;   #  go
        java)                      printf '\ue738 ' ;;   #  java
        rb)                        printf '\ue791 ' ;;   #  ruby
        php)                       printf '\ue73d ' ;;   #  php

        # Data & System
        sql|db|sqlite)             printf '\uf1c0 ' ;;   #  database
        iso|img)                   printf '\uf7c8 ' ;;   #  disk image
        deb|rpm|pkg)               printf '\uf487 ' ;;   #  package

        # Fallback
        *)  [ -x "$p" ] && printf '\uf489 ' || printf '\uf15b ' ;;
    esac
}