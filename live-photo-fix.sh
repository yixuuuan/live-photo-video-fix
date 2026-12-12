#!/bin/bash
# live-photo-fix.sh
# Batch-convert iPhone Live Photo exported videos (UUID-named MOVs) to
# constant-frame-rate MP4 so they play at the right speed with sound
# in CapCut / Premiere / DaVinci Resolve timelines.
#
# Normal camera videos (IMG_xxxx.MOV) are left untouched.
# Originals are deleted only after the MP4 passes a duration check.
#
# Usage:
#   ./live-photo-fix.sh [--dry-run] [--keep] [--all] [--fps N] [--crf N] [folder]
#
#   --dry-run   list what would be converted, change nothing
#   --keep      keep the original MOVs after conversion
#   --all       convert every MOV, not only Live Photo exports
#   --fps N     output frame rate (default 30)
#   --crf N     H.264 quality, lower = better (default 18)
#   folder      folder to process recursively (default: current folder)
#
# Requires: ffmpeg (macOS: brew install ffmpeg)

set -u

DRY_RUN=0
KEEP=0
ALL=0
FPS=30
CRF=18
TARGET="."

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --keep) KEEP=1 ;;
    --all) ALL=1 ;;
    --fps) shift; FPS="$1" ;;
    --crf) shift; CRF="$1" ;;
    -h|--help)
      sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) TARGET="$1" ;;
  esac
  shift
done

if ! command -v ffmpeg >/dev/null 2>&1 || ! command -v ffprobe >/dev/null 2>&1; then
  echo "ffmpeg not found. Install it first:"
  echo "  macOS:   brew install ffmpeg"
  echo "  Windows: winget install Gyan.FFmpeg"
  echo "  Linux:   sudo apt install ffmpeg"
  exit 1
fi

duration_of() {
  ffprobe -v error -show_entries format=duration -of csv=p=0 "$1" 2>/dev/null
}

# durations match within 0.5s?
durations_match() {
  a=$(duration_of "$1"); b=$(duration_of "$2")
  [ -z "$a" ] || [ -z "$b" ] && return 1
  awk -v a="$a" -v b="$b" 'BEGIN { d = a - b; if (d < 0) d = -d; exit (d <= 0.5 ? 0 : 1) }'
}

# Live Photo exports are named like XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX.MOV
# (first group is sometimes shorter). Four dashes is the reliable signal.
is_live_photo_export() {
  case "$1" in
    *-*-*-*-*) return 0 ;;
    *) return 1 ;;
  esac
}

converted=0; skipped=0; failed=0

convert_one() {
  f="$1"; out="$2"; base="$3"
  if [ "$DRY_RUN" = "1" ]; then
    echo "[dry-run] would convert: $f"
    converted=$((converted + 1))
    return
  fi
  echo "Converting: $base"
  if ffmpeg -nostdin -y -loglevel error -i "$f" -vf "fps=$FPS" \
       -c:v libx264 -crf "$CRF" -preset medium -c:a aac -ar 48000 "$out" \
     && durations_match "$f" "$out"; then
    if [ "$KEEP" = "1" ]; then
      echo "  done (original kept)"
    else
      rm "$f"
      echo "  done, original MOV deleted"
    fi
    converted=$((converted + 1))
  else
    echo "  FAILED, original kept: $base"
    rm -f "$out"
    failed=$((failed + 1))
  fi
}

while IFS= read -r -d '' f; do
  base=$(basename "$f")
  out="${f%.*}.mp4"
  if [ "$ALL" = "1" ] || is_live_photo_export "$base"; then
    if [ -f "$out" ] && durations_match "$f" "$out"; then
      if [ "$DRY_RUN" = "1" ]; then
        echo "[dry-run] MP4 already OK, would delete MOV: $f"
      elif [ "$KEEP" = "1" ]; then
        echo "MP4 already OK, keeping MOV (--keep): $base"
      else
        echo "MP4 already OK, deleting MOV: $base"
        rm "$f"
      fi
    else
      convert_one "$f" "$out" "$base"
    fi
  else
    echo "Skipping (normal video): $base"
    skipped=$((skipped + 1))
  fi
done < <(find "$TARGET" -iname "*.mov" -print0)

echo ""
echo "Summary: $converted converted, $skipped skipped, $failed failed."
echo "Live Photo videos are now MP4 (constant ${FPS}fps, H.264 + AAC)."
