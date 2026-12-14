#!/usr/bin/env bash
# Resize race photos for the web and build square thumbnails.
# Usage: scripts/optimize-images.sh [dir ...]   (default: static/img/bc-*)
# Needs ImageMagick (`convert`). Safe to re-run: photos already at or under
# MAX px are left alone, and thumbnails are only made when missing.
set -euo pipefail

MAX=1600     # longest edge of the full-size photo
THUMB=540    # thumbnail edge (displayed at 270px, so 2x for retina screens)
QUALITY=80

dirs=("$@")
[ ${#dirs[@]} -eq 0 ] && dirs=(static/img/bc-*)

for dir in "${dirs[@]}"; do
  mkdir -p "$dir/thumb"
  for img in "$dir"/*.jpg "$dir"/*.jpeg; do
    [ -e "$img" ] || continue
    # -auto-orient applies the camera rotation before -strip removes EXIF
    # (which also removes GPS location data from phone photos).
    convert "$img" -auto-orient -resize "${MAX}x${MAX}>" -strip \
      -interlace Plane -sampling-factor 4:2:0 -quality "$QUALITY" "$img"
    thumb="$dir/thumb/$(basename "$img")"
    if [ ! -e "$thumb" ]; then
      convert "$img" -resize "${THUMB}x${THUMB}^" -gravity center \
        -extent "${THUMB}x${THUMB}" -strip -interlace Plane \
        -quality "$QUALITY" "$thumb"
    fi
  done
done
