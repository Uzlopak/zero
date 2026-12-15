#!/usr/bin/env bash
set -euo pipefail
(($#==2)) || exit 2
checker=$1 cases=$2
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cat > "$work/book.json" <<'JSON'
{"content":"{\"title\":\"The Hobbit\",\"author\":\"J. R. R. Tolkien\",\"year\":1937,\"genre\":\"fantasy\",\"page_count\":310}","calls":[]}
JSON
"$checker" check "$cases" 0 "$work/book.json"
printf '%s\n' '{"content":"Hello.","calls":[]}' > "$work/none.json"
"$checker" check "$cases" 7 "$work/none.json"
sed 's/Tolkien/Wrong author/' "$work/book.json" > "$work/bad.json"
if "$checker" check "$cases" 0 "$work/bad.json" > /dev/null 2>&1;then echo 'checker accepted wrong facts' >&2;exit 1;fi
cat > "$work/call.json" <<'JSON'
{"content":"","calls":[{"id":"call-1","name":"test","arguments":"{\"success\":true}"}]}
JSON
"$checker" call "$cases" 5 "$work/call.json"
if "$checker" check "$cases" 7 "$work/call.json" > /dev/null 2>&1;then echo 'none allowed an executable call' >&2;exit 1;fi
"$checker" check "$cases" 5 "$work/call.json"
sed 's/true/false/' "$work/call.json" > "$work/bad.json"
if "$checker" call "$cases" 5 "$work/bad.json" > /dev/null 2>&1;then echo 'checker accepted invalid arguments' >&2;exit 1;fi
if "$checker" check "$cases" 999999 "$work/book.json" > /dev/null 2>&1;then echo 'checker accepted missing scenario' >&2;exit 1;fi
cat > "$work/stream.sse" <<'SSE'
data: {"choices":[{"delta":{"tool_calls":[{"index":0,"id":"c","function":{"name":"test","arguments":"{\"success\":"}}]},"finish_reason":null}]}

data: {"choices":[{"delta":{"tool_calls":[{"index":0,"function":{"arguments":"true}"}}]},"finish_reason":"tool_calls"}]}

data: [DONE]

SSE
"$checker" fold "$work/stream.sse" > "$work/folded.json"
"$checker" call "$cases" 5 "$work/folded.json"
sed '/\[DONE\]/d' "$work/stream.sse" > "$work/incomplete.sse"
if "$checker" fold "$work/incomplete.sse" > /dev/null 2>&1;then echo 'checker accepted incomplete SSE' >&2;exit 1;fi
printf '%s\n' 'structured checker positive and negative fixtures passed'
