#!/usr/bin/env bash

# Generate thumbnails for supported image and video files using ImageMagick /
# ffmpegthumbnailer, following the Freedesktop thumbnail spec.
# Usage:
#   ./generate-thumbnails-magick.sh [--size normal|large|x-large|xx-large] [--only all|images|videos] --file <path> | --directory <path>

set -u

MAX_JOBS=2
active_tmp_files=()

cleanup() {
    local pids pid
    pids="$(jobs -pr 2>/dev/null || true)"
    if [ -n "$pids" ]; then
        for pid in $pids; do
            pkill -TERM -P "$pid" 2>/dev/null || true
            kill -TERM "$pid" 2>/dev/null || true
        done
        wait $pids 2>/dev/null || true
    fi
    if [ "${#active_tmp_files[@]}" -gt 0 ]; then
        rm -f "${active_tmp_files[@]}" 2>/dev/null || true
    fi
}
trap cleanup INT TERM EXIT

get_thumbnail_size() {
    case "$1" in
        normal) echo 128 ;;
        large) echo 256 ;;
        x-large) echo 512 ;;
        xx-large) echo 1024 ;;
        *) echo 128 ;;
    esac
}

usage() {
    echo "Usage: $0 [--size <size>] [--only all|images|videos] (--file <path> | --directory <path>)"
    exit 1
}

md5() {
    echo -n "$1" | md5sum | awk '{print $1}'
}

urlencode() {
    local str="$1"
    local encoded=""
    local c
    for ((i=0; i<${#str}; i++)); do
        c="${str:$i:1}"
        case "$c" in
            [a-zA-Z0-9.~_-]|/|'('|')'|'*') encoded+="$c" ;;
            *) printf -v hex '%%%02X' "'${c}'"; encoded+="$hex" ;;
        esac
    done
    echo "$encoded"
}

is_supported_image() {
    case "${1,,}" in
        *.jpg|*.jpeg|*.png|*.webp|*.avif|*.bmp|*.svg|*.tif|*.tiff) return 0 ;;
        *) return 1 ;;
    esac
}

is_supported_video() {
    case "${1,,}" in
        *.mp4|*.webm|*.mkv|*.avi|*.mov) return 0 ;;
        *) return 1 ;;
    esac
}

generate_thumbnail() {
    local src="$1"
    local is_video=0
    local is_jpeg=0

    if is_supported_video "$src"; then
        [ "$ONLY_MODE" = "images" ] && return 0
        is_video=1
    elif is_supported_image "$src"; then
        [ "$ONLY_MODE" = "videos" ] && return 0
        case "${src,,}" in
            *.jpg|*.jpeg) is_jpeg=1 ;;
        esac
    else
        return 0
    fi

    local abs_path
    abs_path="$(realpath "$src" 2>/dev/null)" || return 0
    [ -f "$abs_path" ] || return 0

    local encoded_path uri hash out tmp_out
    encoded_path="$(urlencode "$abs_path")"
    uri="file://$encoded_path"
    hash="$(md5 "$uri")"
    out="$CACHE_DIR/$hash.png"
    mkdir -p "$CACHE_DIR"

    if [ -f "$out" ]; then
        return 0
    fi

    tmp_out="${out}.tmp.${BASHPID:-$$}.png"
    trap 'rm -f "$tmp_out" 2>/dev/null || true' INT TERM EXIT

    if [ "$is_video" -eq 1 ]; then
        if command -v ffmpegthumbnailer &>/dev/null; then
            timeout 15 ffmpegthumbnailer -i "$abs_path" -o "$tmp_out" -s "$THUMBNAIL_SIZE" -f >/dev/null 2>&1 || { rm -f "$tmp_out"; return 0; }
        elif command -v ffmpeg &>/dev/null; then
            timeout 15 ffmpeg -nostdin -loglevel error -threads 1 -y -i "$abs_path" -vframes 1 -vf "scale='min(${THUMBNAIL_SIZE},iw)':-2" "$tmp_out" >/dev/null 2>&1 || { rm -f "$tmp_out"; return 0; }
        else
            return 0
        fi
    else
        local magick_args=(
            -limit memory 128MiB
            -limit map 256MiB
            -limit disk 512MiB
            -limit thread 1
            -limit time 10
        )
        if [ "$is_jpeg" -eq 1 ]; then
            local hint_size=$((THUMBNAIL_SIZE * 2))
            magick_args+=(-define "jpeg:size=${hint_size}x${hint_size}")
        fi
        timeout 15 magick "${magick_args[@]}" "${abs_path}[0]" -auto-orient -thumbnail "${THUMBNAIL_SIZE}x${THUMBNAIL_SIZE}" "$tmp_out" >/dev/null 2>&1 || { rm -f "$tmp_out"; return 0; }
    fi

    if [ -s "$tmp_out" ]; then
        mv -f "$tmp_out" "$out"
        printf 'FILE %s\n' "$abs_path"
    else
        rm -f "$tmp_out"
    fi
}

SIZE_NAME="normal"
ONLY_MODE="all"
MODE=""
TARGET=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --file|-f)
            MODE="file"
            TARGET="${2:-}"
            shift 2
            ;;
        --directory|-d)
            MODE="dir"
            TARGET="${2:-}"
            shift 2
            ;;
        --size|-s)
            SIZE_NAME="${2:-normal}"
            shift 2
            ;;
        --only|-o)
            ONLY_MODE="${2:-all}"
            shift 2
            ;;
        *)
            usage
            ;;
    esac
done

case "$ONLY_MODE" in
    all|images|videos) ;;
    *) usage ;;
esac

THUMBNAIL_SIZE="$(get_thumbnail_size "$SIZE_NAME")"
CACHE_DIR="$HOME/.cache/thumbnails/$SIZE_NAME"

if [ -z "$MODE" ] || [ -z "$TARGET" ]; then
    usage
fi

case "$MODE" in
    file)
        if [ ! -f "$TARGET" ]; then
            echo "File not found: $TARGET"
            exit 2
        fi
        generate_thumbnail "$TARGET"
        ;;
    dir)
        if [ ! -d "$TARGET" ]; then
            echo "Directory not found: $TARGET"
            exit 2
        fi
        files=()
        for f in "$TARGET"/*; do
            [ -f "$f" ] || continue
            if is_supported_video "$f"; then
                [ "$ONLY_MODE" = "images" ] && continue
                files+=("$f")
            elif is_supported_image "$f"; then
                [ "$ONLY_MODE" = "videos" ] && continue
                files+=("$f")
            fi
        done

        total="${#files[@]}"
        completed=0
        running=0
        for f in "${files[@]}"; do
            (generate_thumbnail "$f") &
            running=$((running + 1))
            if [ "$running" -ge "$MAX_JOBS" ]; then
                wait -n 2>/dev/null || true
                running=$((running - 1))
                completed=$((completed + 1))
                printf 'PROGRESS %d/%d\n' "$completed" "$total"
            fi
        done
        while [ "$running" -gt 0 ]; do
            wait -n 2>/dev/null || true
            running=$((running - 1))
            completed=$((completed + 1))
            printf 'PROGRESS %d/%d\n' "$completed" "$total"
        done
        ;;
    *)
        usage
        ;;
esac
