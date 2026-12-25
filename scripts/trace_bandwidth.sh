#!/usr/bin/env bash
# Memory bandwidth per kernel from the graphs that --trace-graph writes (labels: src/core/dispatch_label.cpp).
# GB/s and the MB read and written come from the GPU's counters, so they cover weights, activations and KV.
# Record the graphs with ZET_ENABLE_METRICS=1 set, or there are no counters; a dispatch that runs beside others
# has none either. On the Arc 140T also set LD_LIBRARY_PATH=$HOME/.local/opt/unitrace-arc140t/lib/arc140t: the
# system's metrics library cannot make a query pool there. Usage: trace_bandwidth.sh [-n ROWS] [-l GBS] FILE.mmd...
set -euo pipefail

rows=20
limit=69.5  # GB/s, the streaming read measured on the Arc 140T (docs/arc140t.md)
usage() { echo "usage: ${0##*/} [-n ROWS, 0 for all] [-l LIMIT_GBS] FILE.mmd..." >&2; exit 2; }
while getopts 'n:l:' option; do
  case $option in
    n) rows=$OPTARG ;;
    l) limit=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
(($#)) || usage
[[ $rows =~ ^[0-9]+$ && $limit =~ ^[0-9]*[1-9][0-9]*([.][0-9]+)?$ ]] || usage

for file in "$@"; do
  [[ -f $file && -r $file ]] || { echo "${0##*/}: cannot read $file" >&2; exit 1; }
  awk -v rows="$rows" -v limit="$limit" -v file="$file" '
    /^[ \t]*summary\["/ {
      if (match($0, /no counters: [^<"]*/)) why = substr($0, RSTART, RLENGTH)  # asked for, but they did not start
      title = $0; sub(/^[^"]*"/, "", title); sub(/<br\/>.*/, "", title)
    }
    # One node is one dispatch of the recording: name<br/>..."MS ms x RUNS (...)"...<br/>bw=..GB/s (..) rd=..MB wr=..MB
    /^[ \t]*b[0-9]+d[0-9]+\["/ {
      label = $0; sub(/^[^"]*"/, "", label); sub(/"[^"]*$/, "", label)
      n = split(label, field, "<br/>"); name = field[1]; ms = runs = 0; gbs = -1
      for (i = 2; i <= n; i++) {
        if (field[i] ~ /^[0-9.]+ ms x [0-9]+/) { split(field[i], word, " "); ms = word[1]; runs = word[4] }
        else if (field[i] ~ /^bw=[0-9.]+GB\/s/) {
          gbs = substr(field[i], 4) + 0
          match(field[i], /rd=[0-9.]+/); read_mb = substr(field[i], RSTART + 3, RLENGTH - 3) + 0
          match(field[i], /wr=[0-9.]+/); write_mb = substr(field[i], RSTART + 3, RLENGTH - 3) + 0
        }
      }
      total[name] += ms * runs; calls[name] += runs; all += ms * runs
      if (gbs >= 0) {
        counted_ms[name] += ms * runs; weighted[name] += gbs * ms * runs; counted_calls[name] += runs
        reads[name] += read_mb * runs; writes[name] += write_mb * runs
        all_counted += ms * runs; all_weighted += gbs * ms * runs
      }
    }
    END {
      if (!all) { print file ": no kernel nodes" > "/dev/stderr"; exit 1 }
      printf "%s\n%s\n\n", file, title
      printf "%6s %8s %7s %6s %8s %8s %8s %7s  %s\n",
        "share", "ms/call", "calls", "GB/s", "of limit", "read MB", "write MB", "counted", "kernel"
      for (;;) {
        best = ""
        for (name in total)
          if (!(name in done) && (best == "" || total[name] > total[best] || (total[name] == total[best] && name < best)))
            best = name
        if (best == "") break
        done[best] = 1
        if (rows && shown == rows) { more++; more_ms += total[best]; continue }
        shown++
        printf "%5.1f%% %8.3f %7d ", 100 * total[best] / all, total[best] / calls[best], calls[best]
        if (counted_ms[best]) {
          rate = weighted[best] / counted_ms[best]
          printf "%6.1f %7.0f%% %8.2f %8.2f %6.0f%%", rate, 100 * rate / limit, reads[best] / counted_calls[best],
            writes[best] / counted_calls[best], 100 * counted_ms[best] / total[best]
        } else printf "%6s %8s %8s %8s %7s", "-", "-", "-", "-", "-"
        printf "  %s\n", best
      }
      if (more) printf "%5.1f%% in %d more kernels (-n 0 shows all)\n", 100 * more_ms / all, more
      if (all_counted)
        printf "\n%.0f%% of the kernel time is counted, at %.1f GB/s on average (%.0f%% of %.1f). MB are per call; - means no counters.\n",
          100 * all_counted / all, all_weighted / all_counted, 100 * all_weighted / all_counted / limit, limit
      else {
        printf "\nNo GB/s, because the graph has %s.\n",
          why != "" ? why : "no hardware counters: record it with ZET_ENABLE_METRICS=1 set"
        if (why ~ /QueryPool/)
          print "On the Arc 140T, also set LD_LIBRARY_PATH=$HOME/.local/opt/unitrace-arc140t/lib/arc140t when recording."
      }
    }
  ' "$file"
  if [[ $file != "${!#}" ]]; then echo; fi
done
