#!/bin/bash
# Move Steam games (not Proton/runtimes) from the main library to the Lexar library.
# Per game: copy with rsync, verify (dry-run shows no diffs + same byte count), then delete source.
set -u
SRC=/var/home/Russ/.local/share/Steam/steamapps
DST=/var/mnt/lexar/SteamLibrary/steamapps
LOG=/var/home/Russ/steam-move-to-lexar.log
GAMES="945360 379720 286690 597820 1486630 1324780 108600 1144200 1245620 365590 292030 730 460930 236390 2221490"

log(){ echo "$(date '+%F %T') $*" | tee -a "$LOG"; }
bytes(){ du -sb --apparent-size "$@" 2>/dev/null | awk '{s+=$1}END{print s+0}'; }

mkdir -p "$DST"/{common,compatdata,shadercache,workshop/content}
[ -f /var/mnt/lexar/SteamLibrary/libraryfolder.vdf ] || printf '"libraryfolder"\n{\n\t"contentid"\t\t"%s"\n\t"label"\t\t"Lexar"\n}\n' "$(od -An -N8 -tu8 /dev/urandom | tr -d ' ')" > /var/mnt/lexar/SteamLibrary/libraryfolder.vdf

log "START"
for id in $GAMES; do
  m="$SRC/appmanifest_$id.acf"
  [ -f "$m" ] || { log "SKIP $id (no manifest in source; already moved?)"; continue; }
  dir=$(awk -F'"' '/"installdir"/{print $4;exit}' "$m")
  name=$(awk -F'"' '/"name"/{print $4;exit}' "$m")
  paths=("common/$dir")
  for p in "compatdata/$id" "shadercache/$id" "workshop/content/$id"; do [ -e "$SRC/$p" ] && paths+=("$p"); done
  log "COPY $id $name: ${paths[*]}"
  ok=1
  for p in "${paths[@]}"; do
    mkdir -p "$DST/$(dirname "$p")"
    rsync -aH --info=stats1 "$SRC/$p/" "$DST/$p/" >>"$LOG" 2>&1 || { ok=0; log "  rsync FAILED: $p"; break; }
    diffs=$(rsync -aHn --itemize-changes "$SRC/$p/" "$DST/$p/" 2>&1 | grep -v '^\.d' | head -5)
    sb=$(bytes "$SRC/$p"); db=$(bytes "$DST/$p")
    if [ -n "$diffs" ] || [ "$sb" != "$db" ]; then ok=0; log "  VERIFY FAILED $p src=$sb dst=$db diffs=$diffs"; break; fi
    log "  verified $p ($sb bytes)"
  done
  if [ $ok = 1 ]; then
    cp -a "$m" "$DST/"
    [ -f "$SRC/workshop/appworkshop_$id.acf" ] && cp -a "$SRC/workshop/appworkshop_$id.acf" "$DST/workshop/"
    for p in "${paths[@]}"; do rm -rf --one-file-system "${SRC:?}/$p"; done
    rm -f "$m" "$SRC/workshop/appworkshop_$id.acf"
    log "MOVED $id $name"
  else
    log "KEPT $id $name in original library (copy on Lexar left for inspection)"
  fi
done
log "DONE"
