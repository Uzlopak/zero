#!/usr/bin/env bash
# The menu for `zero serve` is built into zero: this runs it.
exec "$(dirname "$0")/../build/zero" "$@"
