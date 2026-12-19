#!/usr/bin/env bash
# =====================================================================
#  BEKIT TOOL 4.0.6 — SECURE INSTALLER (Termux / Linux)
#  ~ $ curl -fsSL https://raw.githubusercontent.com/BEKIT2007/BEKIT_UPLOAD/main/install.sh | bash
#  Interactive installer: Python, Java, Lua, pip libs, license
#  launcher, helper files and the `BEKIT` command. The sealed tool
#  itself is delivered privately by the license server after the
#  license check (never stored in the public GitHub repository).
# =====================================================================
set -u

BEKIT_VERSION="4.0.6"
BEKIT_BASE_URL="${BEKIT_BASE_URL:-https://raw.githubusercontent.com/BEKIT2007/BEKIT_UPLOAD/main}"
BEKIT_HOME="${BEKIT_HOME:-$HOME/.bekit}"
INSTALL_URL="https://raw.githubusercontent.com/BEKIT2007/BEKIT_UPLOAD/main/install.sh"

BEKIT_SHA_BEKIT="31c6e6ebdc3ed5df3cdd51daa4fa58466ec733082982a1fc84cf74f20bd8c021"
BEKIT_SHA_LAUNCHER="7c7299d0403e7a241bff429d0bae60ded5b159dd4db2b16544012fb215b2b0b9"
BEKIT_SHA_VNEXT="3e4541661abae0301cd0cc5cd7834642b7fdc937ae8a17c511474ef481f271b0"
BEKIT_SHA_START_SH="b7af57f08a926102ad32b6b3ccf984e5eb0ee02fdf5ab9640c6a5ffabac6b548"

# ---------- terminal theme ----------
if [ -t 1 ] && [ "${NO_COLOR:-}" = "" ]; then
  IS_TTY=1
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_CYAN=$'\033[38;5;51m'
  C_GOLD=$'\033[38;5;220m'
  C_BGOLD=$'\033[1;38;5;220m'
  C_GREEN=$'\033[38;5;82m'
  C_RED=$'\033[38;5;203m'
  C_MAG=$'\033[38;5;213m'
  C_GRAY=$'\033[38;5;245m'
else
  IS_TTY=0
  C_RESET=""; C_BOLD=""; C_DIM=""
  C_CYAN=""; C_GOLD=""; C_BGOLD=""
  C_GREEN=""; C_RED=""; C_MAG=""; C_GRAY=""
fi

say() { printf '%s\n' "$*"; }
bar() {
  printf '%s==============================================================================================================%s\n' \
    "$C_GOLD" "$C_RESET"
}
die() {
  printf '\n  %s✖ %s%s\n\n' "$C_RED" "$*" "$C_RESET" >&2
  exit 1
}
ok_line() {
  printf '        %s✔%s %s\n' "$C_GREEN" "$C_RESET" "$*"
}
info_line() {
  printf '        %s%s%s\n' "$C_DIM" "$*" "$C_RESET"
}
step() {
  printf '\n  %s%s[%s/%s]%s %s%s%s\n' \
    "$C_MAG" "$C_BOLD" "$1" "$2" "$C_RESET" "$C_BOLD" "$3" "$C_RESET"
}

print_header() {
  say ""
  bar
  say "  ${C_BGOLD}R E A D Y   T O   C O D E${C_RESET}"
  say "  ${C_CYAN}${C_BOLD}BEKIT TOOL${C_RESET} ${C_DIM}v${BEKIT_VERSION}  ·  Secure Installer  ·  Termux / Linux${C_RESET}"
  bar
  say "  ${C_DIM}~ \$ curl -fsSL ${INSTALL_URL} | bash${C_RESET}"
  say ""
}

LOG="$HOME/.bekit_install_$$.log"
TMP_DIR=""
cleanup() {
  rm -f "$LOG" 2>/dev/null || true
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

# run_spin "<label>" <command...>
# Runs a command quietly with an animated spinner (TTY) or a simple line (non-TTY).
run_spin() {
  local label="$1"
  shift
  local rc=0
  if [ "$IS_TTY" = "1" ]; then
    "$@" </dev/null >"$LOG" 2>&1 &
    local pid=$!
    local i=0
    local ch
    while kill -0 "$pid" 2>/dev/null; do
      case $((i % 4)) in
        0) ch='|' ;;
        1) ch='/' ;;
        2) ch='-' ;;
        3) ch='\' ;;
      esac
      printf '\r        %s%s%s %s\033[K' "$C_CYAN" "$ch" "$C_RESET" "$label"
      i=$((i + 1))
      sleep 0.07
    done
    wait "$pid"
    rc=$?
    if [ "$rc" -eq 0 ]; then
      printf '\r        %s✔%s %s\033[K\n' "$C_GREEN" "$C_RESET" "$label"
      if [ -s "$LOG" ] && [ "${SHOW_LOG:-0}" = "1" ]; then
        while IFS= read -r ln; do
          printf '        %s%s%s\n' "$C_DIM" "$ln" "$C_RESET"
        done < "$LOG"
      fi
    else
      printf '\r        %s✖%s %s\033[K\n' "$C_RED" "$C_RESET" "$label"
      tail -n 25 "$LOG" 2>/dev/null | sed 's/^/          /' >&2
    fi
  else
    "$@" </dev/null >"$LOG" 2>&1
    rc=$?
    if [ "$rc" -eq 0 ]; then
      printf '        %s✔%s %s\n' "$C_GREEN" "$C_RESET" "$label"
      if [ -s "$LOG" ] && [ "${SHOW_LOG:-0}" = "1" ]; then
        while IFS= read -r ln; do
          printf '        %s%s%s\n' "$C_DIM" "$ln" "$C_RESET"
        done < "$LOG"
      fi
    else
      printf '        %s✖%s %s\n' "$C_RED" "$C_RESET" "$label" >&2
      tail -n 25 "$LOG" 2>/dev/null | sed 's/^/          /' >&2
    fi
  fi
  return "$rc"
}

# ---------- helper functions (run inside spinner) ----------
check_libs() {
  "$PY" -c 'import Crypto, rich, zstandard' >/dev/null 2>&1
}

pip_install_core() {
  "$PY" -m pip install --quiet --disable-pip-version-check pycryptodome rich zstandard \
    || "$PY" -m pip install --quiet --disable-pip-version-check --break-system-packages pycryptodome rich zstandard
}

pip_install_gmalg() {
  "$PY" -m pip install --quiet --disable-pip-version-check gmalg \
    || "$PY" -m pip install --quiet --disable-pip-version-check --break-system-packages gmalg
}

resolve_python() {
  PY="$(command -v python3 2>/dev/null || command -v python 2>/dev/null || true)"
  [ -n "$PY" ]
}

TOTAL_STEPS=5

print_header

# =====================================================================
#  [1/5] System environment
# =====================================================================
step 1 "$TOTAL_STEPS" "System environment"

if [ "${BEKIT_SKIP_DEPS:-0}" != "1" ] && command -v pkg >/dev/null 2>&1 && [ -n "${PREFIX:-}" ]; then
  NEED=""
  { command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1; } || NEED="$NEED python"
  command -v java >/dev/null 2>&1 || NEED="$NEED openjdk-17"
  { command -v lua >/dev/null 2>&1 || command -v lua5.3 >/dev/null 2>&1 || command -v luac >/dev/null 2>&1; } || NEED="$NEED lua53"

  if [ -n "${NEED# }" ]; then
    install_pkgs() {
      pkg update -y >/dev/null 2>&1 || true
      # shellcheck disable=SC2086
      pkg install -y $NEED
    }
    run_spin "Installing Termux packages:${NEED}" install_pkgs \
      || die "Failed to install system packages:${NEED}"
  else
    ok_line "Termux packages ready (python, openjdk-17, lua53)"
  fi

  if command -v termux-setup-storage >/dev/null 2>&1; then
    if ! ls /storage/emulated/0 >/dev/null 2>&1; then
      info_line "Requesting storage permission — accept the Termux dialog..."
      termux-setup-storage >/dev/null 2>&1 || true
    fi
  fi
elif [ "${BEKIT_SKIP_DEPS:-0}" = "1" ]; then
  ok_line "Skipped system dependency installation (BEKIT_SKIP_DEPS=1)"
else
  ok_line "Using the existing system environment"
fi

resolve_python || die "Python 3 was not found. Install it first (e.g. pkg install python)."

# =====================================================================
#  [2/5] Python libraries
# =====================================================================
step 2 "$TOTAL_STEPS" "Python libraries"

if [ "${BEKIT_SKIP_DEPS:-0}" != "1" ]; then
  if ! check_libs; then
    run_spin "Installing pycryptodome · rich · zstandard" pip_install_core \
      || die "Failed to install required Python libraries"
  fi
  SHOW_LOG=0
  run_spin "Checking optional gmalg support" pip_install_gmalg \
    || info_line "gmalg is optional and was skipped"
  if ! check_libs; then
    die "Required Python libraries are missing (Crypto, rich, zstandard)"
  fi
  ok_line "Crypto, Rich and Zstandard are ready"
else
  ok_line "Skipped Python package installation (BEKIT_SKIP_DEPS=1)"
fi

# =====================================================================
#  [3/5] Workspace & command path
# =====================================================================
step 3 "$TOTAL_STEPS" "Workspace & command path"

mkdir -p "$BEKIT_HOME" || die "Cannot create $BEKIT_HOME"
chmod 700 "$BEKIT_HOME" 2>/dev/null || true
if [ -n "${PREFIX:-}" ] && [ -d "$PREFIX/bin" ]; then
  BIN_DIR="${BEKIT_BIN_DIR:-$PREFIX/bin}"
else
  BIN_DIR="${BEKIT_BIN_DIR:-$HOME/.local/bin}"
fi
mkdir -p "$BIN_DIR" || die "Cannot create $BIN_DIR"

TMP_DIR="$BEKIT_HOME/.bekit_install_tmp_$$"
rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR" || die "Cannot create staging folder $TMP_DIR"
chmod 700 "$TMP_DIR" 2>/dev/null || true

ok_line "Hidden workspace ready at $BEKIT_HOME"
ok_line "Command will be installed at $BIN_DIR/BEKIT"

# =====================================================================
#  [4/5] Download launcher, helper and start script
# =====================================================================
step 4 "$TOTAL_STEPS" "Downloading BEKIT launcher files"

"$PY" - "$BEKIT_BASE_URL" "$TMP_DIR" \
  launcher "$BEKIT_SHA_LAUNCHER" \
  bekit_vnext.py "$BEKIT_SHA_VNEXT" \
  start.sh "$BEKIT_SHA_START_SH" <<'PYDL' || die "Download failed — check your connection and try again"
import hashlib
import os
import sys
import time
import urllib.parse
import urllib.request

base, outdir = sys.argv[1], sys.argv[2]
pairs = [(sys.argv[i], sys.argv[i + 1]) for i in range(3, len(sys.argv), 2)]
tty = sys.stdout.isatty()

if not base:
    print("download failed: empty base URL", file=sys.stderr)
    sys.exit(1)

for name, want in pairs:
    want = want.lower()
    url = base.rstrip("/") + "/" + urllib.parse.quote(name)
    dest = os.path.join(outdir, name)
    last = None
    ok = False

    for attempt in range(4):
        part = dest + ".part"
        try:
            req = urllib.request.Request(
                url, headers={"User-Agent": "Mozilla/5.0 BEKIT-Installer/1.0"}
            )
            if not tty:
                print("        Downloading %s ..." % name)
            with urllib.request.urlopen(req, timeout=90) as r, open(part, "wb") as f:
                total = int(r.headers.get("Content-Length") or 0)
                done = 0
                start = time.time()
                last_draw = 0.0
                while True:
                    b = r.read(1 << 18)
                    if not b:
                        break
                    f.write(b)
                    done += len(b)
                    now = time.time()
                    if now - last_draw > 0.08 or (total and done >= total):
                        last_draw = now
                        elapsed = max(now - start, 0.001)
                        speed = done / elapsed
                        if total > 0:
                            frac = min(1.0, done / float(total))
                            width = 28
                            fill = int(frac * width)
                            bar = "█" * fill + "░" * (width - fill)
                            line = "        %-14s %s %3d%%  %5.2f / %.2f MB  %4.1f MB/s" % (
                                name, bar, int(frac * 100), done / 1048576.0,
                                total / 1048576.0, speed / 1048576.0,
                            )
                        else:
                            line = "        %-14s %5.2f MB  %4.1f MB/s" % (
                                name, done / 1048576.0, speed / 1048576.0,
                            )
                        if tty:
                            sys.stdout.write("\r" + line)
                            sys.stdout.flush()
                if tty:
                    sys.stdout.write("\n")
                    sys.stdout.flush()

            h = hashlib.sha256()
            with open(part, "rb") as f:
                for b in iter(lambda: f.read(1 << 20), b""):
                    h.update(b)
            got = h.hexdigest()
            if got != want:
                last = "SHA-256 mismatch (got %s...)" % got[:16]
                try:
                    os.remove(part)
                except OSError:
                    pass
            else:
                os.replace(part, dest)
                print("        ✔ %s  ·  %.2f MB  ·  SHA-256 OK" % (name, done / 1048576.0))
                ok = True
                break
        except Exception as e:
            last = e
            if tty:
                sys.stdout.write("\n")
                sys.stdout.flush()
            try:
                os.remove(part)
            except OSError:
                pass
        if attempt < 3:
            time.sleep(2)

    if not ok:
        print("download failed: %s (%s)" % (name, last), file=sys.stderr)
        sys.exit(1)
PYDL
ok_line "BEKIT launcher files downloaded and verified"

# =====================================================================
#  [5/5] Install files, command shim & final integrity check
# =====================================================================
step 5 "$TOTAL_STEPS" "Installing & verifying files"

install_workspace_files() {
  "$PY" - "$TMP_DIR" "$BEKIT_HOME" "$BEKIT_SHA_BEKIT" <<'PYINST'
import hashlib
import os
import sys

tmp, home, expected_bekit = sys.argv[1], sys.argv[2], sys.argv[3].lower()
modes = (
    ("launcher", 0o700),
    ("bekit_vnext.py", 0o600),
    ("start.sh", 0o700),
)
for name, mode in modes:
    src = os.path.join(tmp, name)
    if not os.path.isfile(src):
        raise SystemExit("missing staged file: " + name)
    dst = os.path.join(home, name)
    os.chmod(src, mode)
    os.replace(src, dst)
    os.chmod(dst, mode)

try:
    os.chmod(home, 0o700)
except OSError:
    pass

# A stale / old-build BEKIT must not survive an upgrade. The new launcher
# downloads the pinned sealed build from the license server after the
# license check, verifies its SHA-256 and installs it atomically (mode 700).
old = os.path.join(home, "BEKIT")
if os.path.lexists(old):
    keep = False
    try:
        h = hashlib.sha256()
        with open(old, "rb") as f:
            for b in iter(lambda: f.read(1 << 20), b""):
                h.update(b)
        keep = (h.hexdigest().lower() == expected_bekit)
    except OSError:
        keep = False
    if not keep:
        try:
            os.remove(old)
        except OSError:
            pass
    else:
        try:
            os.chmod(old, 0o700)
        except OSError:
            pass

# Remove remnants of the old rejected custom package format.
for old in ("bekit.ldr", "bekit.pkg", ".bekit.pkg.part"):
    try:
        os.remove(os.path.join(home, old))
    except (FileNotFoundError, IsADirectoryError):
        pass
PYINST
}
run_spin "Installing BEKIT launcher files" install_workspace_files \
  || die "Could not install files into $BEKIT_HOME"

install_command_shim() {
  "$PY" - "$BIN_DIR/BEKIT" "$BEKIT_HOME" <<'PYSHIM'
import os
import shlex
import sys

out, home = sys.argv[1], os.path.abspath(sys.argv[2])
launcher = os.path.join(home, "launcher")
text = "#!/bin/sh\nexec " + shlex.quote(launcher) + ' "$@"\n'
tmp = out + ".tmp.%d" % os.getpid()
with open(tmp, "w", encoding="utf-8") as f:
    f.write(text)
os.chmod(tmp, 0o755)
os.replace(tmp, out)
PYSHIM
}
run_spin "Installing BEKIT command shim" install_command_shim \
  || die "Could not install the BEKIT command in $BIN_DIR"

printf '%s  BEKIT\n' "$BEKIT_SHA_BEKIT" > "$BEKIT_HOME/BEKIT.sha256" || true
chmod 600 "$BEKIT_HOME/BEKIT.sha256" 2>/dev/null || true

check_installed() {
  "$PY" - "$BEKIT_HOME" "$BIN_DIR/BEKIT" \
    "$BEKIT_SHA_LAUNCHER" "$BEKIT_SHA_VNEXT" "$BEKIT_SHA_START_SH" "$BEKIT_SHA_BEKIT" <<'PYCHECK'
import hashlib
import os
import sys

home, shim = sys.argv[1], sys.argv[2]
expected = {
    "launcher": sys.argv[3],
    "bekit_vnext.py": sys.argv[4],
    "start.sh": sys.argv[5],
}
for name, want in expected.items():
    p = os.path.join(home, name)
    if not os.path.isfile(p):
        raise SystemExit("missing: " + name)
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    if h.hexdigest() != want.lower():
        raise SystemExit("checksum mismatch: " + name)
sidecar = os.path.join(home, "BEKIT.sha256")
if not os.path.isfile(sidecar):
    raise SystemExit("missing: BEKIT.sha256")
with open(sidecar, "r", encoding="utf-8") as f:
    sidecar_text = f.read().strip().lower()
if not sidecar_text.startswith(sys.argv[6].lower()):
    raise SystemExit("checksum sidecar mismatch: BEKIT.sha256")
for exe in (os.path.join(home, "launcher"), shim):
    if not os.access(exe, os.X_OK):
        raise SystemExit("not executable: " + exe)
try:
    if os.name == "posix" and (os.stat(home).st_mode & 0o077):
        raise SystemExit("workspace permissions are too open: " + home)
except OSError:
    pass
PYCHECK
}
SHOW_LOG=1 run_spin "Final SHA-256 integrity check" check_installed \
  || die "Post-install verification failed"
SHOW_LOG=0

rm -rf "$TMP_DIR" 2>/dev/null || true
TMP_DIR=""

# =====================================================================
#  Done
# =====================================================================
say ""
bar
say "  ${C_GREEN}${C_BOLD}✔ BEKIT v${BEKIT_VERSION} INSTALLED SUCCESSFULLY${C_RESET}"
say ""
say "  ${C_BGOLD}R E A D Y   T O   C O D E${C_RESET}"
say ""
say "  ${C_GOLD}~ \$ BEKIT${C_RESET}"
say "  ${C_DIM}First run: enter your license key once. The sealed tool is${C_RESET}"
say "  ${C_DIM}downloaded after verification and later launches resume silently.${C_RESET}"
say ""
say "  ${C_GRAY}Hidden runtime: $BEKIT_HOME${C_RESET}"
say "  ${C_GRAY}Work folders  : /storage/emulated/0/UNCLE BEKIT TOOL${C_RESET}"
say "  ${C_GRAY}Command       : $BIN_DIR/BEKIT${C_RESET}"
say "  ${C_GRAY}Re-run the same installer command anytime to update.${C_RESET}"
bar
say ""

if [ "$(command -v BEKIT 2>/dev/null || true)" != "$BIN_DIR/BEKIT" ]; then
  say "  ${C_GOLD}!${C_RESET} ${C_BOLD}$BIN_DIR${C_RESET} is not in your PATH yet:"
  say "    ${C_CYAN}export PATH=\"$BIN_DIR:\$PATH\"${C_RESET}"
  say ""
fi
