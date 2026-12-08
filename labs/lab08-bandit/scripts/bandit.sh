#!/usr/bin/env bash
# bandit.sh — open an SSH session to one OverTheWire Bandit level.
# Usage: ./bandit.sh <level-number>     e.g. ./bandit.sh 5
# The password is typed at the SSH prompt; it is never stored in this file.
set -euo pipefail

host="bandit.labs.overthewire.org"
port=2220

die() {
    printf 'bandit.sh: %s\n' "$1" >&2
    printf 'usage: bandit.sh <level-number>\n' >&2
    exit 2
}

[[ $# -eq 1 ]] || die "need exactly one argument, the level number (got $#)"
[[ $1 =~ ^[0-9]+$ ]] || die "'$1' is not a level number (digits only)"

level=$((10#$1))
printf 'Connecting to bandit%d@%s on port %d ...\n' "$level" "$host" "$port"
exec ssh -p "$port" "bandit${level}@${host}"
