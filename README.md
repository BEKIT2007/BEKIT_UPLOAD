# BEKIT TOOL v4.0.6

```
R E A D Y   T O   C O D E
```

Build date: `2026-12-19` · sealed with the user's own `BEKIT_ENC.py`
(native C loader, layered encrypted seal, in-memory decrypt only).

## Install (Termux / Linux)

```bash
curl -fsSL https://raw.githubusercontent.com/BEKIT2007/BEKIT_UPLOAD/main/install.sh | bash
```

Then run:

```bash
BEKIT
```

Typing `BEKIT` opens the **license launcher**. On the first launch, enter
your license key; once it is verified the launcher obtains a short-lived
install token bound to this license and device, downloads the sealed
`BEKIT` tool (unless a hash-valid local copy already exists), verifies
its pinned SHA-256 and starts it automatically.

The key is saved in `~/.bekit/launcher_key` (mode `600`) and later
launches verify it silently — no license page and no retyping. If the
saved key is expired or invalid it is cleared and the license page asks
for a new key. If the internet is unavailable, the connection error is
shown and the saved key is kept for the next online launch.

## What the installer does

- Checks/installs Python, Java (`openjdk-17`), Lua 5.3 and the required
  Python libraries (`pycryptodome`, `rich`, `zstandard`, optional `gmalg`).
- Downloads `launcher`, `bekit_vnext.py` and `start.sh` from this
  repository (the sealed `BEKIT` binary is **not** stored here).
- Verifies the SHA-256 of every downloaded file before installing it.
- Creates the hidden workspace `~/.bekit/` with mode `700`, installs the
  launcher (`700`), helper (`600`), `start.sh` (`700`) and
  `BEKIT.sha256` (`600`) there, preserving existing state (`device_id`,
  `launcher_key`, `keys/`, `plugins/`, caches and helpers), then adds
  the `BEKIT` command to `$PREFIX/bin` (Termux) or `~/.local/bin`
  (Linux).
- Removes an outdated/mismatched local `~/.bekit/BEKIT`; the launcher
  re-downloads the pinned build after license verification.

## Security

- `BEKIT` is the single sealed tool binary built with `BEKIT_ENC.py`
  (native C loader, ChaCha20-Poly1305 layered seal, HKDF-SHA256 key
  isolation, fragmentation/decoys and binary hardening). Its Python source
  is decrypted in memory only and is **never written to disk**; integrity
  is verified before execution.
- The sealed `BEKIT` binary is not published on public GitHub. After a
  successful license + Telegram check, `/api/v1/verify` issues a
  short-lived HMAC install token bound to the hashed license key, device
  ID and current package hash. Only then can the launcher fetch the
  package from `/api/v1/package/BEKIT`; the Worker re-checks the token,
  device and package integrity before serving it.
- The launcher pins the expected sealed-tool SHA-256, verifies the
  server-provided hash, streams the download to a temporary file,
  verifies the full SHA-256, sets mode `700` and atomically replaces
  `~/.bekit/BEKIT`. A missing/invalid/stale token or hash mismatch never
  spawns the tool.
- The license launcher verifies the key with the license server before
  handing the tool password to `BEKIT` in RAM only (environment variables
  are cleared after launch). A saved key is re-verified on every launch
  and only auto-resumes after a successful server check.
- `BEKIT` validates the signed license cache (HMAC + HWID binding) before
  opening the main menu.
- Every installer download is checked against SHA-256 hashes embedded in
  `install.sh`, and `BEKIT.sha256` / `SHA256SUMS.txt` / `SHA256SUMS` are
  published for manual verification.

## Hidden runtime and work folders

- Hidden runtime (mode `700`): `~/.bekit/` holds the launcher, sealed
  `BEKIT` (after first licensed launch), `bekit_vnext.py`, device ID,
  saved license key, keys, caches and config.
- Work/output folders: `/storage/emulated/0/UNCLE BEKIT TOOL/` on
  Android/Termux. If that path is unavailable, the tool falls back to
  `$HOME/UNCLE BEKIT TOOL/`.

## Delivery files and checksums

| File | Role | SHA-256 |
|---|---|---|
| `BEKIT` | sealed tool — delivered by the license server (not in this repo) | `31c6e6ebdc3ed5df3cdd51daa4fa58466ec733082982a1fc84cf74f20bd8c021` |
| `launcher` | license launcher + gated download (first-run key prompt, silent auto-resume) | `7c7299d0403e7a241bff429d0bae60ded5b159dd4db2b16544012fb215b2b0b9` |
| `bekit_vnext.py` | adaptive helper engine | `3e4541661abae0301cd0cc5cd7834642b7fdc937ae8a17c511474ef481f271b0` |
| `start.sh` | Termux / Android start script | `b7af57f08a926102ad32b6b3ccf984e5eb0ee02fdf5ab9640c6a5ffabac6b548` |
| `README.txt` | customer-facing English guide | `51c26f813b80d45ae41f34426e73210e909d5ad100809769fec7dc5fb2b3842b` |
| `install.sh` | one-line installer with embedded SHA-256 hashes | `86f9e0754fb775e463bd50b3c377958d7b65d361a8469d9159b1bff7523b68e8` |

File sizes: `BEKIT` 3,479,648 bytes · `launcher` 176,755 bytes ·
`bekit_vnext.py` 10,564 bytes · `start.sh` 1,050 bytes.

The sealed `BEKIT` binary is delivered only by the license Worker after a
valid license check; this repository carries its checksum (`BEKIT.sha256`)
but not the binary. Original folder checksums are in
[`SHA256SUMS.txt`](SHA256SUMS.txt); public repository checksums are in
[`SHA256SUMS`](SHA256SUMS).

## Distribution files

- `install.sh` — one-line installer
- `BEKIT.sha256`, `launcher`, `bekit_vnext.py`, `start.sh`
- `README.txt`, `README.md`, `version.txt`
- `SHA256SUMS.txt`, `SHA256SUMS`

Re-run the install command anytime to update.

## Note

Run `termux-setup-storage` once if Termux does not have storage access yet.
