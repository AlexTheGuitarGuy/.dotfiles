# TODO

Personal open tasks. Work tasks live in the work repo.

## Windows

- [ ] Decide which PSP saves Ludusavi should back up. The `Emulator saves: PSP` custom game covers `psp backup\PSP\SAVEDATA`
      and the DaedalusX64 `SaveStates`, but not `psp\shit` (Final Fantasy Type-0, Metal Gear with about 860 MB of data,
      Worms) or DaedalusX64 `SaveGames`, all under `C:\my_files\games\emulators\PSP (portable)\`. Also decide on three save
      folders of games that are no longer installed (two Ren'Py folders in `%APPDATA%\RenPy`, one Godot folder in
      `%APPDATA%\Godot\app_userdata`) that no Ludusavi entry covers.
- [ ] Check the Steam non-Steam games synced from `C:\my_files\games\shortcuts` by `C:\my_files\games\tools\Sync-SteamShortcuts.ps1`
      (scheduled task `Sync Steam game shortcuts` at logon; it skips the sync when Steam already runs). After the next logon
      check that the task's last result is 0. In Big Picture start a few games and check: Ludusavi dialogs can be handled with
      the controller, playtime counts, overlay works. When a new shortcut is added, check that it shows up in the `non-steam`
      collection (the logon sync writes the collection file locally; Steam only uploads it with the next collection change). Every game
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

- [ ] LibreWolf roadarium exemptions (fingerprinting and Tridactyl blacklist) were committed on Windows and never
      built on Linux. In the work flake run `nix flake update dotfiles`, build `.#dell-g5`, commit `flake.lock`, then
      switch and check that keys typed in app.roadarium.com reach the site.
- [ ] Move every account that supports it to passkeys (stored in Proton Pass). Start with
      the important ones (mail, GitHub, Google, bank), keep the password plus 2FA where passkeys are not offered.
- [ ] Fix the undervolt with PowerMonkey (UEFI undervolting driver for Intel, runs before any OS). It worked until
      Windows was reinstalled and broke after that. Likely cause: the reinstall rewrote the UEFI boot order or the
      ESP entries, so PowerMonkey is no longer started. Check the boot entries (`efibootmgr -v`) and whether its
      `.efi` is still on the ESP; systemd-boot can also chain it. Unknown: where the old PowerMonkey build and its
      config are, and the offsets that were stable.
- [ ] Move everything possible to Proton, mainly mail: Proton Mail as the main address, then change the email on
      every account tied to the old Gmail address (Proton Pass lists them), forward the old address meanwhile.
      Unknown: which Proton plan, and whether a custom domain is wanted.
- [ ] Decide the backup layout before setting up restic (raised 2026-11-23 on Windows). Idea: the T7 (931 GB, 629 GB
      free, exFAT, restic works on it) holds one restic repo for Windows and Linux (dedup, versions, encryption).
      Problem: the T7 also holds data that exists only there (Movies, Family, Phone backups, Japanese, Documents and
      the rest), which is an original, not a backup, and a T7 repo shares the disk with it. So the T7 itself needs a
      second copy elsewhere, at least its unique part: keep `~/t7-backup-*` (or a restic copy of it) on the Linux
      disk, the old 970 EVO, or a cloud repo. Everything is in one place today; only a cloud repo would be offsite.
- [ ] Free up Google Drive (full as of 2026-11-23): move every file that does not need to be reachable from
      anywhere onto the T7, or onto whichever SSD the backup layout item picks, and keep on Drive only what has to be
      online. First list the largest folders (https://drive.google.com/drive/quota, sorted by size, or rclone with the
      `ludusavi-1789487517` remote in the Windows `rclone.conf`) and check the bin, which still counts. Copy, verify,
      then delete on Drive. The old `ludusavi-backup` folder on Drive can simply be
      deleted, but only once restic runs: Ludusavi backs up locally only since 2026-11-23 (Drive remote removed, all
      48 games in `C:\my_files\games\ludusavi-backup`, 8.3 GB), and restic carries that folder offsite. Unknown: which Google
      account it is (a Drive search through the connector found no files) and what is on it.
- [ ] Delete the full T7 copy `~/t7-backup-2026-11-09` (368 GB) and `~/t7-cleanup` once nothing is missing
      on the reorganized drive, and only after the T7-only data has another copy (see the backup layout item);
      today this is that copy. `Games\Saves` and `Games\Emulators` are no longer on the drive: they were moved to
      `C:\my_files\games\saves\old-pc` and `C:\my_files\games\emulators` on 2026-11-23 (every file checked by
      SHA-256 before deleting), so count them as present. The same holds for `Music - song ideas\Ableton User Library`
      (now in `Documents\Ableton\User Library`) and `muzica mea\Samples` (now in `C:\my_files\music\samples`).
      `Music - song ideas\FL Studio and plugin data` was deleted on purpose (FL 12 factory content and installer
      leftovers, nothing of the user's), and so was `Misc\Old PC\old-windows-configs` (caches, logs, no stored
      credentials).
- [ ] Backups with restic, target per the backup layout item: the T7, the old Kubuntu 970 EVO (wipes that disk; not
      in the laptop and not at hand on 2026-11-20) or a cloud repo. The Windows T7 tasks are done (2026-11-23), so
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
