# TODO

Personal open tasks. Work tasks live in the work repo.

## Windows

- [ ] Move the T7-only data (about 300 GB, see the Linux backup layout item) to its Windows locations. First check
      that C: has at least 350 GB free. Verify each folder after copying (file count, or hashes). Also turn off Fast
      Startup, so Linux can mount the Windows disk read-only for restic (ntfs3 refuses a hibernated volume).
- [ ] Once restic runs, make sure it covers `C:\my_files\games\tools\` (the Steam sync and Ludusavi shortcut scripts, the
      hand-made Steam art in `art\` and the icons in `icons\`). Nothing else keeps a copy; they are not in git.
- [ ] Decide on three save folders of games that are no longer installed (two Ren'Py folders in `%APPDATA%\RenPy`, one
      Godot folder in `%APPDATA%\Godot\app_userdata`) that no Ludusavi entry covers: back them up or delete them.
- [ ] Check the Steam non-Steam games synced from `C:\my_files\games\shortcuts` by `C:\my_files\games\tools\Sync-SteamShortcuts.ps1`
      (scheduled task `Sync Steam game shortcuts` at logon; it skips the sync when Steam already runs). After the next logon
      check that the task's last result is 0. In Big Picture start a few games and check: playtime counts, overlay works
      (Ludusavi no longer asks; only an older-than-live restore prompts, see `--ask-downgrade`). Check that the `non-steam`
      collection still lists the games: Steam keeps non-Steam games out of the uploaded collection, so their membership
      lives only in the local collection file the sync writes. Every game
      has artwork now (Steam store pages, or hand-made files in `C:\my_files\games\tools\art\<shortcut name>\`); check
      that it looks right in Big Picture.
- [ ] Set Windows up for a power user: configure PowerToys and remove the bloat (preinstalled apps, ads and
      suggestions, telemetry where it can be turned off). Unknown: which PowerToys modules are wanted and which
      debloat tool, if any (decide when starting).
- [ ] Earphones (Nothing Ear (a)) do not connect on Windows again (2026-11-26), although the pairing still
      shows. Likely they were paired again on Linux after the 2026-11-12 key sync, so Windows holds an old key.
      Try: case in and out, then Connect in Settings, Bluetooth. If that fails, pair on Windows only, boot Linux,
      run `sudo bt-sync-windows-key` (do not pair on Linux), then boot Windows and check they connect without
      pairing. If Windows still needs pairing, `modules/nixos/laptop/bt-sync-windows-key.sh` may need to copy
      the LE keys too (it copies only the classic link key).

## Linux

- [ ] Move every account that supports it to passkeys (stored in Proton Pass). Start with
      the important ones (mail, GitHub, Google, bank), keep the password plus 2FA where passkeys are not offered.
- [ ] Fix the undervolt with PowerMonkey (UEFI undervolting driver for Intel, runs before any OS). It worked until
      Windows was reinstalled and broke after that. Likely cause: the reinstall rewrote the UEFI boot order or the
      ESP entries, so PowerMonkey is no longer started. Confirmed 2026-11-30: entry `Boot0000 temp` points at
      `\EFI\PowerMonkey\bootx64.efi` but is inactive and not first in BootOrder (`0002,0004,0000,0001,0003`); only
      `0003 Nix` and `0004 Linux Boot Manager` are active. The user switched it off because with it on, boot hung in
      an endless SSD integrity check. The `.efi` is gone: `/boot/EFI` holds only `BOOT Dell Linux Microsoft nixos
      systemd`, so that entry points at a missing file, which likely made the Dell firmware fall into its recovery
      check. Supporting evidence: `/boot/EFI/Dell/logs/diags_current.xml` (newest run only, 2026-10-31) shows the
      SupportAssist preboot diagnostics testing memory and hard drive after "No bootable devices found", aborted
      with F2; it may be from the NixOS install rather than the PowerMonkey entry. Fixing needs a fresh PowerMonkey build with the offsets compiled in, copied to the ESP, then
      the entry switched on (or chained from systemd-boot). Unknown: the old build or source, and the offsets that
      were stable. Not in `~` on Linux nor in `~/t7-backup-2026-11-09` (searched 2026-11-30 for `*powermonkey*` and
      `CONFIGURATION.c`). Still to search: the old Kubuntu 970 EVO (the user will connect it; mount read-only, search
      its root and ESP) and the Windows disk; the friend's modified `CONFIGURATION.c` would give the offsets back.
      Built 2026-11-30: `~/projects/powermonkey/build/PowerMonkey-80mV.efi` (upstream clone, `CONFIGURATION.c` cut
      down to -80 mV core and cache, nothing else, no OC lock; upstream file kept as `CONFIGURATION.c.upstream`;
      built with EDK2 202602, GCC5 toolchain, in a nix shell). Installed 2026-11-30 as the manual systemd-boot entry `/boot/loader/entries/powermonkey.conf` (file `/boot/EFI/PowerMonkey/PowerMonkey.efi`, not the default; remove both to undo). Test 2026-11-30: it hangs on a black screen before its banner (EDK2 HelloWorld from the same toolchain runs fine, so the PowerMonkey code hangs, cause unknown). The overclock lock is off (MSR 0x194 bit 20 = 0) and a -10 mV write through MSR 0x150 read back fine, so undervolting works on BIOS 1.27.0 without any unlock. Options: a trace build (`ENABLE_MINILOG_TRACING`) to find the hang, or `services.undervolt` on Linux plus ThrottleStop on Windows. Linux now uses `services.undervolt` at -80 mV core and cache (hosts/dell-g5, 2026-11-30). Bench (`~/projects/powermonkey/uv-bench.sh`, results in `results.tsv` there; 60 s stress-ng on 6 threads, AC): stock 84/89 °C and 89/92 °C (second run started warmer), -80 mV 74/77 and 75/79 °C avg/peak, same 3999 MHz, throughput within noise (9181-9616 ops/s), so no clock stretching. Next: try -100 mV with the same bench, check Windows (ThrottleStop, VBS) or debug PowerMonkey with a trace build, and delete the test boot entries. Old next step: run it from that entry, check with
      `intel-undervolt read`, then stress test. Plan for that: build upstream https://github.com/psyq321/PowerMonkey (EDK2; the i7-9750H, Coffee Lake, is
      supported; Secure Boot is off), start at about -80 mV core and cache with nothing else changed, copy it to the
      ESP with systemd-boot kept as fallback, then stress test (`stress-ng` plus a game or a build) and step down
      10-20 mV until unstable, then back off one step. Stale entries that could be deleted: `0000 temp` and `0001 Ubuntu` (old Kubuntu shim).
- [ ] Move everything possible to Proton, mainly mail: Proton Mail as the main address, then change the email on
      every account tied to the old Gmail address (Proton Pass lists them), forward the old address meanwhile.
      Unknown: which Proton plan, and whether a custom domain is wanted.
- [ ] Backup layout, decided 2026-11-30: one restic repo on the T7 for Windows and Linux, no second SSD, no cloud.
      The data that exists only on the T7 (Movies, Family, Phone backups, Japanese, Documents and the rest, about
      300 GB) moves to its Windows locations (see the Windows item), so the T7 ends up holding only the repo. Order:
      move on Windows, verify on Linux against `~/t7-backup-2026-11-09`, set up restic, first backup plus a test
      restore, then wipe the old files on the T7 and delete `~/t7-backup-*` and `~/t7-cleanup`.
- [ ] Maybe much later: an offsite (cloud) restic copy. Not wanted for now (2026-11-30).
- [ ] Free up Google Drive (full as of 2026-11-23): move every file that does not need to be reachable from
      anywhere onto the T7, or onto whichever SSD the backup layout item picks, and keep on Drive only what has to be
      online. First list the largest folders (https://drive.google.com/drive/quota, sorted by size, or rclone with the
      `ludusavi-1789487517` remote in the Windows `rclone.conf`) and check the bin, which still counts. Copy, verify,
      then delete on Drive. The old `ludusavi-backup` folder on Drive can simply be
      deleted, but only once restic runs: Ludusavi backs up locally only since 2026-11-23 (Drive remote removed, all
      48 games in `C:\my_files\games\ludusavi-backup`, 8.3 GB), and restic carries that folder offsite. Unknown: which Google
      account it is (a Drive search through the connector found no files) and what is on it.
- [ ] Delete the full T7 copy `~/t7-backup-2026-11-09` (368 GB) and `~/t7-cleanup` once nothing is missing
      on the reorganized drive, and only after the moved T7 data is on Windows and in a verified restic backup (see
      the backup layout item); until then this is its only other copy. `Games\Saves` and `Games\Emulators` are no longer on the drive: they were moved to
      `C:\my_files\games\saves\old-pc` and `C:\my_files\games\emulators` on 2026-11-23 (every file checked by
      SHA-256 before deleting), so count them as present. The same holds for `Music - song ideas\Ableton User Library`
      (now in `Documents\Ableton\User Library`) and `muzica mea\Samples` (now in `C:\my_files\music\samples`).
      `Music - song ideas\FL Studio and plugin data` was deleted on purpose (FL 12 factory content and installer
      leftovers, nothing of the user's), and so was `Misc\Old PC\old-windows-configs` (caches, logs, no stored
      credentials).
- [ ] Backups with restic into one repo on the T7 (see the backup layout item). The Windows T7 tasks are done (2026-11-23), so
      the Windows data is in its final place. Measured 2026-11-23, about 65-75 GB before compression, plus about
      9 GB for `my_files\games\emulators` (ROMs and ISOs now only on C:):
      - Linux, about 30 GB: `~` without `t7-backup-*`, `t7-cleanup`, `.cache`, `.npm`, `.local/share/pnpm`,
        `.local/share/Steam`, `.minikube`, Trash, and `node_modules`, `dist`, `.nx`, `coverage` under `projects`.
        Keep `.git` and `.excluded/`. Five repos have no remote (`univer/asociatie-app`, `go/http_postgres_server`,
        `minecraft_mods/skinwalker`, `monorepo/ang2.0`, `python/deepsek-test`).
      - Windows, about 40 GB, from Linux via a read-only mount of `/dev/sda2` (ntfs3): `Users\Alex` without
        `AppData\Local`; `my_files` with `music\projects`, `samples`, `libraries`, `music\learn\songs` and `unmixed`
        (own Transcribe files), `games\saves`, `games\ludusavi-backup`, `games\emulators`, `gamedev`, `images`, `books and docs`, `art`,
        `anki`, `hlam` (a dump of the old D: drive with bookmarks and unsaved notes).
      - Left out: the guitar and sound design courses (20 GB), the Addictive Drums 2 installer
        (16 GB, unless it cannot be downloaded again), game installs, `OS-isos`, `programs`.
- [ ] Decide whether to switch opencode to Pi.
- [ ] Try `pass` (the standard Unix password manager, gpg-encrypted files in a git repo) instead of Proton Pass
      (from the old Trello board).
- [ ] Try Emacs (from the old Trello board).
- [ ] Blocked (firmware): lag on battery: unplugged, any load stutters a bit, most visible in Hyprland animations (window and
      workspace switching), although the power profile is performance. Hyprland renders on the Intel iGPU
      (no `AQ_DRM_DEVICES` dGPU without an external screen). Seen 2026-11-10 on battery: one busy core
      only reaches 1.5 GHz (turbo is 4.5), all cores 1.3 GHz, at 58°C, so it is a clamp, not heat. Likely
      the firmware cap on battery, which may also hold back the iGPU. On AC, same settings: one core
      4.2 GHz, all cores 3.9 GHz, so the cap is confirmed. Tested 2026-11-20: setting the `alienware-wmi`
      platform profile to performance changes nothing (still 1.6 GHz flat on every core at 61°C), and every
      software limit is open (scaling_max 4.5 GHz, turbo on, max_perf_pct 100, PL1 90 W, no thermal
      throttles). Battery is at 82% of design capacity. So the firmware or EC clamps on battery; on Dell this
      is by design and not reachable from Linux. Same stutter on the laptop screen and on the external one;
      blur and shadows off made no difference. Only unblocks if the BIOS setup (F2) has a battery or turbo
      option, or Dell ships a BIOS newer than 1.27.0. Checked 2026-11-20 with `fwupdmgr get-updates` (LVFS,
      Dell publishes there): none; the newest Dell advisories name 1.26.0 (2023), so the model looks done.
      Do not clear BD PROCHOT with `wrmsr`.

## Phone

Pixel 8 Pro:

- [ ] Delete unneeded photos and videos. Check first which ones only exist on the phone (Google Photos backup on
      or off) so nothing is lost.
- [ ] Show Apple emoji system-wide. Stock Android without root cannot swap the system emoji font; the usual way is
      root (Magisk) plus an emoji font module. Unknown: whether the phone is rooted, and whether a no-root option
      (a launcher or keyboard that renders its own emoji) is enough.
- [ ] Bottom search bar on the home screen should search with DuckDuckGo in IronFox; today it only works with a
      Chromium browser. The Pixel Launcher bar is tied to the Google app, so the likely fixes are a search widget
      from IronFox or DuckDuckGo in its place, or another launcher. Unknown: which bar exactly (Pixel Launcher or a
      widget).

Old Samsung phone:

- [ ] Install an open source Android (LineageOS or another custom ROM). Unknown: the model, so which ROMs support
      it; check its codename on the LineageOS and XDA device lists first.

## Anki

- [ ] Create Anki decks with AI help: first ask for the best strategy, card format and review flow for learning
      foreign languages (focus on Dutch), then build the decks:
      - Dutch.
      - English, from the words bookmarked in the dictionary app on the Pixel.
      - Romanian, from the words bookmarked in the dictionary app on the Pixel.
      Unknown: which dictionary apps they are and whether they can export their bookmarks (otherwise screenshots or
      a manual list). Old Anki data lives in `C:\my_files\anki` on Windows.
