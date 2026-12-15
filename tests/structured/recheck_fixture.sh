#!/usr/bin/env bash
set -euo pipefail
(($#==2)) || exit 2
checker=$(realpath "$1");recheck=$(realpath "$2")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
printf '%s\n' '{"cases":[{"name":"none","expect_no_calls":true}]}' > "$work/cases.json"
for variant in plain mtp;do for temperature in 0 0.7;do for stream in false true;do
  directory="$work/$variant/t$temperature-s$stream-none";mkdir -p "$directory"
  printf '%s\n' '{"choices":[{"message":{"content":"Hello.","tool_calls":[]},"finish_reason":"stop"}]}' > "$directory/turn-0.raw"
done;done;done
bash "$recheck" "$work" "$work/cases.json" "$checker" > "$work/success.log"
jq -e '.runs==8 and .passed==8' "$work/results.json" >/dev/null
jq -e '.pairs==4 and .identical==4' "$work/mtp-equality.json" >/dev/null
# A previous successful transcript must not survive a failed replay. Empty
# transcripts on both sides must not count as bit-identical model responses.
for variant in plain mtp;do printf '%s\n' '{' > "$work/$variant/t0-sfalse-none/turn-0.raw";done
if bash "$recheck" "$work" "$work/cases.json" "$checker" > "$work/failure.log" 2>&1;then
  echo 'recheck accepted corrupted model responses' >&2;exit 1
fi
jq -e '.runs==8 and .passed==6' "$work/results.json" >/dev/null
jq -e '.pairs==4 and .identical==3' "$work/mtp-equality.json" >/dev/null
printf '%s\n' 'archived-response recheck and stale-transcript rejection passed'
