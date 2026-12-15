#!/usr/bin/env bash
# Split the generated flowchart by recorded batch for manageable Mermaid rendering.
set -euo pipefail
(($#==2)) || { echo 'usage: split_trace_graph.sh PHASE.mmd NEW_DIRECTORY' >&2;exit 2; }
source_graph=$1;destination=$2
[[ -f $source_graph && ! -e $destination ]] || exit 2
rg -q '^flowchart TD$' "$source_graph"
rg -q '^  summary\[' "$source_graph"
mkdir -p "$destination"
awk -v directory="$destination" '
  /^flowchart / || /^  classDef / || /^  summary\[/ { header=header $0 "\n";next }
  /^  subgraph b[0-9]+\[/ {
    if(file!="")close(file)
    match($0,/b[0-9]+/);batch=substr($0,RSTART,RLENGTH);file=directory "/" batch ".mmd"
    printf "%s",header > file
    print "  slice[\"Kernel slice: summary totals and time shares refer to the whole containing phase\"]" >> file
    print batch ".mmd " $0 >> (directory "/index.txt")
  }
  /^  b[0-9]+d[0-9]+ --> / {
    batch=$1;sub(/d.*/,"",batch);print >> (directory "/" batch ".mmd");next
  }
  {if(file!="")print >> file}
' "$source_graph"
if [[ ! -s $destination/index.txt ]];then printf 'No recorded batch in this phase.\n' > "$destination/index.txt";fi
