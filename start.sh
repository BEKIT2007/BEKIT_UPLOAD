#!/data/data/com.termux/files/usr/bin/bash
# ─────────────────────────────────────────────────────────────
#  UNCLE BEKIT TOOL V4 — Termux / Android launcher
#  Runs the sealed license page, then the sealed tool.
# ─────────────────────────────────────────────────────────────
cd "$(dirname "$0")" || exit 1

if [ ! -x ./launcher ]; then
    chmod 700 ./launcher 2>/dev/null
fi

# Termux libs must be discoverable by the sealed binaries.
if [ -n "${PREFIX:-}" ] && [ -d "$PREFIX/lib" ]; then
    export LD_LIBRARY_PATH="$PREFIX/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi

if [ -x ./launcher ]; then
    exec ./launcher "$@"
fi

echo "launcher is missing or not executable."
echo "Try:  chmod +x launcher   then run ./start.sh again"
echo "The folder must live in your home (~), not on /sdcard."
exit 1
