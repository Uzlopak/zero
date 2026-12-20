#!/bin/sh
# Loaded only into the local test server, never the harness or a deployed server.
set -eu
export LD_PRELOAD="${ZERO_READINESS_PRELOAD:?Set ZERO_READINESS_PRELOAD}"
exec "${ZERO_READINESS_BINARY:?Set ZERO_READINESS_BINARY}" "$@"
