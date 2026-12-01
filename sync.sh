#!/usr/bin/env bash
set -uo pipefail
target=ghcr.io/tognatale/base-images
failed=0
while read -r image; do
  [ -z "$image" ] && continue
  repo=${image%%:*}
  tag=${image#*:}
  dst="$target:${repo##*/}-$tag"
  if [[ "$repo" == */* ]]; then sources=("docker.io/$image"); else sources=("mirror.gcr.io/library/$image" "docker.io/library/$image"); fi
  done_one=0
  for src in "${sources[@]}"; do
    if docker buildx imagetools create --tag "$dst" "$src" >/dev/null 2>&1; then
      echo "ok   $dst from $src"; done_one=1; break
    fi
  done
  [ "$done_one" = 1 ] || { echo "FAIL $image"; failed=1; }
done < images.txt
exit $failed
