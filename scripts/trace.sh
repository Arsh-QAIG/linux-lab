#!/usr/bin/env bash

if [[ $# -ne 1 || "$1" == -* ]]; then
    printf 'Usage: %s HOSTNAME\n' "$0" >&2
    exit 2
fi

HOST=$1
LOG_DIR="trace-logs"

if ! mkdir -p "$LOG_DIR"; then
    printf 'Could not create log directory: %s\n' "$LOG_DIR" >&2
    exit 1
fi

LOG=$(mktemp "$LOG_DIR/trace_$(date +%Y%m%d_%H%M%S)_XXXXXX.log") || exit 1
had_error=0

run_step() {
    local name=$1
    shift

    printf '\n== %s ==\n' "$name" | tee -a "$LOG"

    if "$@" >>"$LOG" 2>&1; then
        printf '[OK]\n' | tee -a "$LOG"
    else
        local status=$?
        printf '[FAILED: exit code %s]\n' "$status" | tee -a "$LOG"
        had_error=1
    fi
}

run_step "DNS lookup" dig "$HOST"
run_step "Ping" ping -c 4 "$HOST"
run_step "Route" traceroute -m 15 -w 2 "$HOST"
run_step "HTTPS headers" curl -sS -D - -o /dev/null --max-time 15 "https://$HOST/"

printf '\nLog saved to: %s\n' "$LOG"
exit "$had_error"
