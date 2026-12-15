#!/bin/bash
# BC-250 CPU OC A/B test. Run with sudo. Confirms 40 CUs, then tests each candidate
# for DUR seconds under combined CPU (result-verified xz round-trips) + GPU (Ollama) load.
# Ends by re-applying the boot config (/etc/bc250-smu-oc.conf). Log: ~/bc250-oc-ab.log
set -u
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
U=${SUDO_USER:?run with sudo}; H=$(getent passwd "$U" | cut -d: -f6)
LOG=$H/bc250-oc-soak.log
APPLY="python3 $H/.local/lib/python3.14/site-packages/bc250_apply.py"
DUR=${DUR:-1800}
VERIFY=${VERIFY:-8}; HOGS=${HOGS:-8}
CANDIDATES=${CANDIDATES:?set CANDIDATES=freq:scale}
W=$(mktemp -d /var/tmp/ocab.XXXX); trap 'kill $(jobs -p) 2>/dev/null; rm -rf "$W"' EXIT

log(){ echo "$(date '+%F %T') $*" | tee -a "$LOG"; sync; }
chown $U: "$LOG" 2>/dev/null

log "===== SOAK START candidates=[$CANDIDATES] dur=${DUR}s"
log "--- CU status"
/usr/local/bin/bc250-cu-live-manager status 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -E "CUs active|CPU  " | tee -a "$LOG"
log "--- online CPUs: $(cat /sys/devices/system/cpu/online)"

head -c 24M /dev/urandom > "$W/ref"; REF=$(sha256sum < "$W/ref" | cut -c1-64)

cpu_worker(){ # verified integer/memory load; prints a line per error
  local n=0
  while :; do
    h=$(xz -T1 -2 -c "$W/ref" | xz -dc | sha256sum | cut -c1-64)
    n=$((n+1)); [ "$h" = "$REF" ] || echo "ERR worker$1 iter$n" >> "$W/errors"
    echo $n > "$W/iter.$1"
  done
}
gpu_worker(){
  local p; p=$(printf 'Summarize the history of computing in detail. %.0s' {1..60})
  while :; do
    curl -s -m 120 localhost:11434/api/generate -d "{\"model\":\"huihui_ai/deepseek-r1-abliterated:8b\",\"prompt\":\"$p\",\"stream\":false,\"think\":false,\"options\":{\"num_predict\":200,\"num_ctx\":8192}}" >/dev/null \
      && echo ok >> "$W/gpu_ok" || echo fail >> "$W/gpu_fail"
  done
}
sample(){
  local v w t e m g
  read -r v w < <(sensors bc250_vrm-* 2>/dev/null | awk -F: '/CPU Voltage/{split($2,a," ");v=a[1]}/CPU Power/{split($2,b," ");w=b[1]; if(b[2]=="mW")w=w/1000}END{print v,w}')
  t=$(sensors k10temp-* | awk '/Tctl/{gsub(/[+°C]/,"",$2);print $2}')
  e=$(sensors amdgpu-* | awk '/edge/{gsub(/[+°C]/,"",$2);print $2}')
  m=$(cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq | awk '{s+=$1;n++}END{printf "%.0f",s/n/1000}')
  echo "$v $w $t $e $m"
}

for c in $CANDIDATES; do
  f=${c%%:*}; s=${c##*:}
  log "--- cooldown before $f/$s"
  for i in $(seq 1 90); do t=$(sensors k10temp-* | awk '/Tctl/{gsub(/[+°C]/,"",$2);print int($2)}'); [ "$t" -lt 55 ] && break; sleep 2; done
  printf '[overclock]\nfrequency = %s\nscale = %s\nmax_temperature = 90\n' $f $s > "$W/cand.conf"
  $APPLY --apply "$W/cand.conf" >>"$LOG" 2>&1 || { log "APPLY FAILED $f/$s"; continue; }
  log "TESTING $f MHz scale $s for ${DUR}s (SOAK: $VERIFY verify + $HOGS stress + GPU) — if the log ends here, this froze"
  rm -f "$W"/errors "$W"/iter.* "$W"/gpu_ok "$W"/gpu_fail; : > "$W/samples"
  for i in $(seq 1 $VERIFY); do cpu_worker $i & done
  stress --cpu $HOGS >/dev/null 2>&1 &
  gpu_worker &
  end=$((SECONDS+DUR))
  while [ $SECONDS -lt $end ]; do sample >> "$W/samples"; sleep 2; done
  kill $(jobs -p) 2>/dev/null; wait 2>/dev/null; pkill -x xz; pkill -x stress
  iters=$(cat "$W"/iter.* 2>/dev/null | awk '{s+=$1}END{print s+0}')
  errs=$(wc -l < "$W/errors" 2>/dev/null || echo 0)
  gok=$(wc -l < "$W/gpu_ok" 2>/dev/null || echo 0); gf=$(wc -l < "$W/gpu_fail" 2>/dev/null || echo 0)
  stats=$(awk 'NR>15{n++;v+=$1;w+=$2;t+=$3;m+=$5; if($1>vm)vm=$1; if($3>tm)tm=$3; if($4>em)em=$4; if(mn==""||$5<mn)mn=$5}END{printf "avgMHz=%.0f minMHz=%d avgVcore=%.3fV maxVcore=%.3fV avgCPUW=%.1f avgTctl=%.1f maxTctl=%.1f maxGPUedge=%.0f",m/n,mn,v/n,vm,w/n,t/n,tm,em}' "$W/samples")
  log "RESULT $f/$s: $stats cpu_iters=$iters cpu_errors=$errs gpu_ok=$gok gpu_fail=$gf"
  cp "$W/samples" "$H/bc250-oc-soak-samples-${f}_${s}.txt" 2>/dev/null; chown $U: "$H"/bc250-oc-soak-samples-* 2>/dev/null
done

log "--- restoring boot config"
$APPLY --apply /etc/bc250-smu-oc.conf >>"$LOG" 2>&1 && log "restored $(grep -E 'frequency|scale' /etc/bc250-smu-oc.conf | tr '\n' ' ')"
log "===== SOAK DONE"
chown $U: "$LOG"
