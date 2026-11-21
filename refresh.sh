#!/usr/bin/env bash
# Refresh the four backup feeds byte-exact from live Remote Config
# (SETUP.md step 1), then copy hk to hksamsung. Pure pull: reads RC, writes only files in this repo.
# Delegates to the RC toolkit (auth via gcloud) — see
# radioapp-firebase-rest/CLAUDE.md for the full station-update routine.
# (hksamsung is not an rc.py market since 2026-08-11: flavor deprecated
# 2026-08-02; its feed is a byte copy of hk, see below.)
set -euo pipefail
rc="$(cd "$(dirname "$0")/.." && pwd)/radioapp-firebase-rest/rc.py"
[ -f "$rc" ] || { echo "missing $rc — clone radioapp-firebase-rest next to this repo" >&2; exit 1; }

for m in hk hktw sg my; do
  python3 "$rc" sync "$m" --targets backup
done

# hksamsung is deprecated and shares hk's RC value: keep its feed a byte copy of hk.
here="$(cd "$(dirname "$0")" && pwd)"
cp "$here/stations-hk.json" "$here/stations-hksamsung.json"

echo
echo "Sanity-check 'git diff' (should look like recent station edits),"
echo "then commit and push — an unpushed backup feed is a stale fallback."
