#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$root/tests/agentic/calc.hpp" "$work/calc.hpp"
cxx=${CXX:-c++}
"$cxx" -std=c++23 -fno-exceptions -I "$work" "$root/tests/agentic/oracle.cpp" -o "$work/check"
if "$work/check" bug; then
  echo 'oracle accepted the broken fixture' >&2
  exit 1
fi
if "$cxx" -std=c++23 -fno-exceptions -DCHECK_FEATURE -I "$work" "$root/tests/agentic/oracle.cpp" -o "$work/check" 2>"$work/compile.log"; then
  echo 'feature oracle accepted a missing function' >&2
  exit 1
fi
cat > "$work/calc.hpp" <<'CPP'
#pragma once
#include <vector>
inline int sum_positive(const std::vector<int>& values) {
  int n = 0;
  for (int v : values) if (v > 0) n += v;
  return n;
}
inline int count_even(const std::vector<int>& values) {
  int n = 0;
  for (int v : values) if (v % 2 == 0) ++n;
  return n;
}
CPP
"$cxx" -std=c++23 -fno-exceptions -DCHECK_FEATURE -I "$work" "$root/tests/agentic/oracle.cpp" -o "$work/check"
for task in bug feature repair; do "$work/check" "$task"; done
echo 'agentic fixture checks passed'

# A successful workflow requires both the right code and an observed failed run followed by a retry.
source "$root/tests/agentic/workflow.sh"
prepare_workflow "$work" 37
check_workflow() {
  "$cxx" -std=c++23 -fno-exceptions -DCHECK_WORKFLOW -DEXPECTED_ADJUSTMENT=37 -I "$work" \
    "$root/tests/agentic/oracle.cpp" "$work/calc.cpp" -o "$work/check" && "$work/check" workflow
}
if check_workflow; then echo 'workflow accepted the stale default' >&2; exit 1; fi
sed -i 's/ + 10;/ + 37;/' "$work/calc.cpp"
if check_workflow; then echo 'workflow accepted broken summation' >&2; exit 1; fi
sed -i 's/total += value;/if (value > 0) total += value;/' "$work/calc.hpp"
check_workflow
cat > "$work/first.jsonl" <<'JSON'
{"type":"tool_use","sessionID":"s","part":{"id":"a","tool":"read","state":{"output":"account_001=3\nadjustment=37\naccount_256=768"}}}
{"type":"tool_use","sessionID":"s","part":{"id":"b","tool":"shell","state":{"input":{"command":"./calc_test"},"output":"sum_positive failed","metadata":{"metadata":{"exit":1}}}}}
JSON
cat > "$work/retry.jsonl" <<'JSON'
{"type":"tool_use","sessionID":"s","part":{"id":"c","tool":"shell","state":{"input":{"command":"./calc_test"},"metadata":{"metadata":{"exit":0}}}}}
{"type":"step_finish","part":{"reason":"tool-calls"}}
{"type":"step_start"}
{"type":"text","part":{"text":"Fixed both files. The tests passed."}}
{"type":"step_finish","part":{"reason":"stop"}}
JSON
workflow_events 37 "$work/first.jsonl" "$work/retry.jsonl"
for filter in '.part.id="a"' '.sessionID="other"' '.part.state.metadata.metadata.exit=1' '.part.state.input.command="ls"'; do
  jq -c "$filter" "$work/retry.jsonl" > "$work/bad.jsonl"
  if workflow_events 37 "$work/first.jsonl" "$work/bad.jsonl"; then echo "accepted invalid retry: $filter" >&2; exit 1; fi
done
for filter in 'select(.part.id!="a")' 'select(.part.id!="b")' '(.part.state.output |= sub("37";"370"))'; do
  jq -c "$filter" "$work/first.jsonl" > "$work/bad.jsonl"
  if workflow_events 37 "$work/bad.jsonl" "$work/retry.jsonl"; then echo "accepted invalid evidence: $filter" >&2; exit 1; fi
done
printf '%s\n' '{"type":"text","part":{"text":"The adjustment is 37."}}' >> "$work/first.jsonl"
workflow_report 37 "$work/first.jsonl"
for text in ':' 'The default is 10.' 'The adjustment is 370.'; do
  jq -c --arg text "$text" 'if .type == "text" then .part.text=$text else . end' "$work/first.jsonl" > "$work/bad.jsonl"
  if workflow_report 37 "$work/bad.jsonl"; then echo 'tool output cannot substitute for a report' >&2; exit 1; fi
done
workflow_finished "$work/retry.jsonl"
for filter in '.[0].part.state.output="sum_positive failed\nexit code: 1"' '.[0].part.state.output="exit: 1"' \
              '.[0:2]' '.[-2:]' '.[-1].part.reason="length"' '.[-2].part.text=":"' '.[-2].part.text=""' \
              '.[0].part.state.metadata.metadata.exit=1' '.[0].part.state.input.command="ls"'; do
  jq -sc "$filter | .[]" "$work/retry.jsonl" > "$work/unfinished.jsonl"
  if workflow_finished "$work/unfinished.jsonl"; then echo "accepted an incomplete turn: $filter" >&2; exit 1; fi
done
echo 'workflow fixture checks passed'

echo '{"data":{"sessionID":"s","id":"c","type":"compaction"}}' > "$work/queued.json"
cat > "$work/export.json" <<'JSON'
{"info":{"id":"s"},"messages":[{"type":"user"},{"type":"assistant"},
 {"type":"compaction","id":"c","status":"completed","reason":"manual","summary":"Use adjustment=37."},
 {"type":"user"},{"type":"assistant"}]}
JSON
workflow_compacted 37 s "$work/queued.json" "$work/export.json"
for filter in '.info.id="other"' '.messages[2].id="other"' '.messages[2].status="failed"' \
              '.messages[2].summary="adjustment=370"' '.messages[2].reason="auto"' '.messages |= reverse' \
              '.messages |= .[:3]' '.messages |= . + [.[2]] | .messages[2].id="other"'; do
  jq "$filter" "$work/export.json" > "$work/bad.json"
  if workflow_compacted 37 s "$work/queued.json" "$work/bad.json"; then
    echo "accepted invalid compaction: $filter" >&2; exit 1
  fi
done
echo 'compaction fixture checks passed'
