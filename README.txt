============================================================
  UNCLE BEKIT TOOL V4  —  v4.0.6 PRO
  by AHMED ABDELFTA7  |  Telegram: @UNCLE_BEKIT
  Channel: https://t.me/BEKIT_TOOLS
  Build: 2026-12-19
============================================================

WHAT YOU RECEIVED
-----------------
  start.sh        <- start here (Termux / Android)
  launcher        <- license launcher (first run: enter license key)
  bekit_vnext.py  <- helper engine
  README.txt      <- this file
  BEKIT.sha256    <- checksum of the sealed BEKIT tool
  SHA256SUMS.txt  <- checksums of the delivery files

  No key file is needed - type the key once on the first launch.

  The sealed BEKIT binary is NOT stored in the public repository.
  After your license key passes verification, the launcher downloads
  the sealed tool from the license server, verifies its SHA-256 and
  installs it privately in ~/.bekit/ (mode 700).

  Hidden runtime (mode 700):  ~/.bekit/
  Work/output folders       :  /storage/emulated/0/UNCLE BEKIT TOOL/


REQUIREMENTS
------------
  - Termux (Android, arm64)
  - Python 3.14 inside it:          pkg install -y python
  - Java 17 inside it:              pkg install -y openjdk-17
  - Lua 5.3 inside it:              pkg install -y lua53
  - Python libs: pycryptodome, rich, zstandard (gmalg optional)
  - Internet for the first run (license check + helper downloads)


INSTALL (ONE COMMAND — RECOMMENDED)
-----------------------------------
  https://raw.githubusercontent.com/BEKIT2007/BEKIT_UPLOAD/main/install.sh

  Copy and run the one-line installer command for this release:

      curl -fsSL https://raw.githubusercontent.com/BEKIT2007/BEKIT_UPLOAD/main/install.sh | bash

  The installer checks/installs missing packages and Python libraries,
  downloads the launcher and helper files, verifies every SHA-256 hash,
  installs the hidden workspace in ~/.bekit/ (mode 700) and adds the
  BEKIT command to your PATH.

  Then start the tool by typing:

      BEKIT

  Typing BEKIT opens the license launcher on the first run. Enter your
  key there; after it is verified, the launcher downloads the sealed tool
  (if missing or outdated), verifies its pinned SHA-256, and starts it.
  Later launches verify the saved key automatically without asking again.
  If the saved key is expired or invalid it is cleared and the license
  page asks for a new key. If the internet is down, the launcher shows a
  connection error and keeps the saved key for the next online launch.


MANUAL FIRST RUN  (Termux)
--------------------------
  1) Copy this whole folder to the hidden workspace ~/.bekit,
     NOT to /sdcard:

         cp -r bekit_dist ~/.bekit
         chmod 700 ~/.bekit
         cd ~/.bekit

     (/sdcard cannot run programs — the exec bit is dropped there.)

  2) Make the launcher executable once:

         chmod +x start.sh launcher

  3) Start:

         ./start.sh

     On the first run the BEKIT license page opens and asks for your key:

         License key
         ┌──────────────────────────────────┐
         │  type your key here              │
         └──────────────────────────────────┘

     Type the key and press Enter. It is checked with the server, and
     only then does the launcher download the sealed BEKIT binary into
     this hidden folder (mode 700), verify its SHA-256, and start it.
     The key is remembered on this device (in ~/.bekit/launcher_key,
     mode 600), so next time you only type:

         BEKIT

     Later launches verify the saved key automatically without asking
     again. The license page only returns if the saved key is expired
     or invalid (then enter a new key), or if this is a first activation.
     When the internet is down, a connection error is shown and the
     saved key is kept for the next online launch.

  Do not delete ~/.bekit/device_id or ~/.bekit/launcher_key: the device
  ID binds your license to this device, and the saved key lets future
  launches start without retyping it.


WHAT HAPPENS ON START
---------------------
  1. First run: the license page asks for your key. Later runs: the
     saved key is verified silently (no page, no prompt). The launcher
     sends the device ID with the key for verification.
       - key accepted  -> the launcher obtains a short-lived install
                          token bound to this license and device
       - key rejected  -> nothing runs, 3 wrong keys lock the device
       - saved key expired/invalid -> it is cleared and the page asks
                          for a new key
       - internet down -> error shown; saved key is kept for next launch
  2. If ~/.bekit/BEKIT is missing or its SHA-256 differs from the
     pinned hash, the launcher downloads the sealed tool via that token,
     verifies the SHA-256, and replaces it atomically with mode 700.
  3. The sealed tool decrypts itself in memory only and verifies its
     integrity before running. Its source is never written to disk.
  4. Helper files are downloaded and verified by SHA-256.
  5. If Java / Lua 5.3 / Python libraries are missing, the tool helps
     you install them (Termux: pkg / pip).
  6. All work/output folders are created under:
         /storage/emulated/0/UNCLE BEKIT TOOL/
     Runtime files (launcher, sealed BEKIT, helper, config, keys,
     caches) stay hidden next to the tool in ~/.bekit/ (mode 700).

  First start may take a little longer while the tool and helpers are
  downloaded. Later starts reuse the verified local copy.


MAIN MENU
---------
  1  PAK Tool            unpack / build / patch / inject / search
  2  Lua Tool            compile / decompile / T24 / recovery / auto-decrypt
  3  OBB Tool            unzip / rezip OBB + unpack / repack
  4  GAMEPATCH TOOL      unpack / repack / build / decompile / compile
  5  Universal Crypto    encrypt / decrypt any file with a password
  6  Cleanup             clear result folders
  7  Open Folder         open working directories
  8  About / PRO         developer profile + feature matrix
  9  Session Stats       operations counter for this session
  T  Tools / Setup       install / repair helper tools
  S  Custom Shield       password cipher for game files
  U  Update              check / download official updates
  0  Exit

  Language: press  L  inside the tool to switch languages.


UPDATES
-------
  The tool checks for updates by itself on start and from menu U.
  Every update is verified before it is installed; a broken download
  is rejected and the old version keeps working. Restart after an
  update to switch to the new build.


TROUBLESHOOTING
---------------
  "Permission denied"
      -> you copied to /sdcard. Move the folder to ~ and run
         chmod +x start.sh launcher

  "cannot execute: required file not found" / "libpython3.14.so"
      -> Python is missing or too old:  pkg install -y python
         (needs Python 3.14)

  "Invalid license key" / "License expired"
      -> the saved key is wrong or expired. It is cleared; the license
         page asks for a valid replacement key.

  "Cannot reach the license server"
      -> no internet, or the server is unreachable. Connect and retry;
         your saved key is kept for the next online launch.

  "The sealed tool (BEKIT) could not be downloaded or verified"
      -> the license server did not issue a valid download token, the
         network dropped, or the package hash did not match. Check your
         connection and license key, then run BEKIT again.

  "Device locked after 3 wrong attempts"
      -> the seller must unlock the device from the admin panel.

  "Some helpers are still missing"
      -> connection dropped during setup. Open menu T -> 1 again.

  Slow terminal / broken animation
      -> set BEKIT_NO_ANIM=1 before starting.

  "Device identity mismatch"
      -> the license cache belongs to another device ID. Contact the seller.


SUPPORT
-------
  Telegram: @UNCLE_BEKIT
  Channel : https://t.me/BEKIT_TOOLS

Every file is brand-marked for AHMED ABDELFTA7 / UNCLE BEKIT.
Do not redistribute without permission.
