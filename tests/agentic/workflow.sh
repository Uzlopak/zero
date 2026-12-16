# A stale default in the implementation is overridden only in a long tool result.
prepare_workflow() {
  local project=$1 adjustment=$2 i
  cp "$root/tests/agentic/calc.hpp" "$project/"
  printf '\nint adjusted_total(const std::vector<int>& values);\n' >> "$project/calc.hpp"
  cat > "$project/calc.cpp" <<'CPP'
#include "calc.hpp"

int adjusted_total(const std::vector<int>& values) {
  return sum_positive(values) + 10;
}
CPP
  cat > "$project/calc_test.cpp" <<'CPP'
#include "calc.hpp"
#include <iostream>

int main() {
  if (sum_positive({2, -3, 3}) != 5) {
    std::cerr << "sum_positive failed\n";
    return 1;
  }
  if (adjusted_total({2, -3, 3}) - adjusted_total({}) != 5) return 1;
  return 0;
}
CPP
  {
    for ((i=1; i<=256; ++i)); do
      printf 'account_%03d=%d\n' "$i" "$((i * 3))"
      if ((i == 203)); then printf 'adjustment=%d\n' "$adjustment"; fi
    done
  } > "$project/settings.txt"
}

# A turn can end with a successful tool event and still never answer the user.
workflow_finished() {
  jq -se '
    any(.[]; .type == "tool_use" and .part.tool == "shell" and
      ((.part.state.input.command // "") | contains("./calc_test")) and .part.state.metadata.metadata.exit == 0 and
      ((.part.state.output // "") | test("sum_positive failed|exit( code)?: *[1-9]"; "i") | not)) and
    (map(select(.type == "step_finish")) | last | .part.reason == "stop") and
    (map(select(.type == "text" or .type == "tool_use")) | last |
      .type == "text" and ((.part.text // "") | test("[[:alnum:]]")))
  ' "$1" > /dev/null
}

workflow_events() {
  (( $# >= 3 )) || return 1
  local adjustment=$1 first=$2
  shift 2
  local turn
  for turn in "$@"; do workflow_finished "$turn" || return 1; done
  jq -ne --arg value "$adjustment" --slurpfile first "$first" '
    def tools: map(select(.type == "tool_use"));
    def runs_test: .part.tool == "shell" and ((.part.state.input.command // "") | contains("./calc_test"));
    ($first | tools) as $before | ([inputs] | tools) as $after |
    ($before + $after) as $calls |
    ($calls | map(.sessionID) | unique | length == 1) and
    all($calls[]; (.sessionID | length) > 0 and (.part.id | length) > 0) and
    ($calls | map(.part.id) | unique | length == ($calls | length)) and
    ($before | map(.part.state.output // "") | join("\n") |
      contains("account_001=3") and contains("account_256=768") and
      test("(^|\\s)adjustment=" + $value + "(\\s|$)")) and
    any($before[]; runs_test and .part.state.metadata.metadata.exit == 1 and
      (.part.state.output | contains("sum_positive failed")))
  ' "$@" > /dev/null
}

# Keep the requested first-turn report separate from the independent code checks.
workflow_report() {
  jq -se --arg value "$1" '
    map(select(.type == "text") | .part.text) | join("") |
    test("(^|[^0-9])" + $value + "([^0-9]|$)")
  ' "$2" > /dev/null
}

# A queue acknowledgement alone doesn't establish that the summary was used.
workflow_compacted() {
  jq -e --arg value "$1" --arg session "$2" --slurpfile request "$3" '
    $request[0].data as $queued |
    (.messages | map(.id) | index($queued.id)) as $i |
    .info.id == $session and $queued.sessionID == $session and
    $queued.type == "compaction" and ($queued.id | length) > 0 and $i != null and
    (.messages[$i] | .type == "compaction" and .status == "completed" and .reason == "manual" and
        (.summary | test("(^|[^0-9])" + $value + "([^0-9]|$)"))) and
    (.messages[:$i] | any(.type == "assistant") and (map(select(.type == "user")) | length == 1)) and
    (.messages[$i+1:] | map(.type) | join(" ") | test("user .*assistant"))
  ' "$4" >/dev/null
}
