# TODO

Personal open tasks. Work tasks live in the work repo.

## Windows

- [ ] Move the T7-only data (about 300 GB, see the Linux restic item) to its Windows locations. First check
      that C: has at least 350 GB free. Verify each folder after copying (file count, or hashes). Also turn off Fast
      Startup, so Linux can mount the Windows disk read-only for restic (ntfs3 refuses a hibernated volume).
- [ ] Compare the old Drive Ludusavi backup, now only on the T7
      (`/run/media/alex/T7/google-drive-2026-12-01/ludusavi-backup`, 8124 files, verified against Drive before it was
      deleted there on 2026-12-01), with `C:\my_files\games\ludusavi-backup`; keep anything only the old one has.
      The Google Drive cleanup is otherwise done (2026-12-01, account at 4.26 of 15 GiB on 2026-12-02): top-level files, `Shit`, 24 Google Docs (as Office
      files in `google-docs-archive/`, for the user to sort) and this backup are on the T7 and deleted on Drive. Stays
      on Drive on purpose: 8 Google Docs, `RetroArch sync`, the trip media in the other person's shared folders (never
      touch), the WhatsApp/Viber backups (about 1.2 GiB). Move `google-drive-2026-12-01/` along with the other T7 data.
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
- [ ] Try ThrottleStop as the Windows undervolt (-80 mV core and cache, like Linux), as the alternative to
      PowerMonkey (see the Linux PowerMonkey item; PowerMonkey stays until this is proven). Known from forum
      reports (2026-12-02 research), to check here:
      - VBS / Core Isolation Memory Integrity blocks the voltage register: turn it off, then delete
        `ThrottleStop.INI` once and reboot (it gets corrupted when started with VBS on). Some also had to turn off
        the Virtual Machine Platform feature, which WSL2 and Docker Desktop need. Major Windows updates may turn
        VBS back on, so recheck after each.
      - Start at logon through Task Scheduler (highest privileges), plus a trigger on wake, and untick "stop if
        the computer switches to battery". Check the offset after a sleep and wake cycle (ThrottleStop FIVR
        window or HWiNFO).
      - Defender: one report of a block (likely a company ASR policy); check it is not flagged.
      Decided 2026-12-02: undervolt on Windows is wanted (gaming), so VBS goes off. If WSL2 or Docker Desktop
      stop working because of it, note which and decide then.
      Done when: the offset holds across boots and wakes, on AC and battery, for a few days. Then PowerMonkey can
      be dropped (Linux already covers boot and wake with `services.undervolt`).
- [ ] Check what is in `C:\my_files\anki` (old Anki data or exports; the old decks were deleted 2026-12-02 and are
      not needed) and most likely delete it; then drop `anki` from the restic Windows paths.
- [ ] Set Windows up for a power user: configure PowerToys and remove the bloat (preinstalled apps, ads and
      suggestions, telemetry where it can be turned off). Proposal (2026-12-02): restore point first; O&O
      ShutUp10++ for privacy and telemetry (only toggles, easy to undo); Win11Debloat for preinstalled apps, ads
      and suggestions (open source, each change can be reverted, removed apps come back from the Store); skip
      Chris Titus WinUtil's tweaks (some weaken update or encryption protections). PowerToys modules to start
      with: Command Palette (launcher), FancyZones (window layouts), Keyboard Manager, Text Extractor, Peek,
      PowerRename, Always On Top; the rest off. FancyZones, not a tiling WM (decided 2026-12-02: games and
      Ableton want free or fullscreen windows; tiling stays on Linux).
- [ ] Earphones (Nothing Ear (a)) do not connect on Windows again (2026-11-26), although the pairing still
      shows. Likely they were paired again on Linux after the 2026-11-12 key sync, so Windows holds an old key.
      Try: case in and out, then Connect in Settings, Bluetooth. If that fails, pair on Windows only, boot Linux,
      run `sudo bt-sync-windows-key` (do not pair on Linux), then boot Windows and check they connect without
      pairing. If Windows still needs pairing, `modules/nixos/laptop/bt-sync-windows-key.sh` may need to copy
      the LE keys too (it copies only the classic link key).

## Linux

- [ ] Move every account that supports it to passkeys (stored in Proton Pass). Start with
      the important ones (mail, GitHub, Google, bank), keep the password plus 2FA where passkeys are not offered.
- [ ] PowerMonkey (https://github.com/psyq321/PowerMonkey, UEFI undervolt that runs before any OS) so the undervolt
      works for Windows and Linux alike. On hold (2026-12-02) until the Windows ThrottleStop item is decided: if
      ThrottleStop holds on Windows and `services.undervolt` keeps working on Linux, drop this item. State 2026-11-30:
      - Undervolting works on BIOS 1.27.0 without any unlock: overclock lock off (MSR 0x194 bit 20 = 0), a write
        through the OC mailbox (MSR 0x150) reads back. Linux already runs -80 mV through `services.undervolt`.
      - Build: `~/projects/powermonkey/build/PowerMonkey-80mV.efi` (upstream clone, `CONFIGURATION.c` cut down to
        -80 mV core and cache, nothing else, no OC lock; upstream file kept as `CONFIGURATION.c.upstream`; EDK2
        202602, GCC5 toolchain, nix shell with `gcc-ar` from `gcc.cc` on PATH and `NIX_HARDENING_ENABLE=`).
      - It hangs on a black screen before printing its banner when started from a systemd-boot entry; EDK2
        HelloWorld from the same toolchain runs fine, so the cause is in PowerMonkey (before the banner it only
        runs `DetectCpu`, which reads BCLK through the mailbox, and the TSC setup). The test entries are deleted.
      - Next: a trace build (`ENABLE_MINILOG_TRACING` in `CONFIGURATION.h`) and a photo of where it stops; maybe
        try an older EDK2 or GCC. Upstream issue #25: the trace build fails on GCC (`memset` undeclared in
        `MiniLog.c`, unused `nprinted`); add `#include <string.h>` and drop `nprinted`. Upstream issue #13 is the
        same symptom (freeze before anything runs, in `DetectPackages`, i9-11950H), unanswered. Others started
        it from the UEFI shell (`shellx64.efi`) rather than a boot entry; worth one try.
      - Limit (upstream issues #18, #22): PowerMonkey runs only at boot, so the offset is gone after every S3 wake.
        Linux keeps `services.undervolt` for the resume reapply either way; Windows would need its own reapply on
        wake (or hibernate instead of sleep). So PowerMonkey covers cold boots only, not "OS-independent" fully.
        Once it runs: first in the firmware BootOrder before systemd-boot.
      - The friend's modified build may hold a fix or the old offsets: search the old Kubuntu 970 EVO (the user
        will connect it; mount read-only, root and ESP) and the Windows disk. Not in `~` or `~/t7-backup-*`.
      - The old firmware entries `0000 temp` (missing PowerMonkey file; with it on, boot fell into Dell's preboot
        diagnostics) and `0001 Ubuntu` (old Kubuntu shim) were deleted 2026-12-02. Left: `0002` Windows Boot
        Manager (inactive), `0003` Nix fallback, `0004` systemd-boot. No `ubuntu` folder left on the ESP.
- [ ] S3 sleep (`mem_sleep_default=deep`, hosts/dell-g5, since 2026-12-01; s2idle left the closed laptop warm and
      drained in a backpack overnight): works. Wake, display, Wi-Fi, Bluetooth and the undervolt are fine; overnight
      2026-12-01 to 12-02 it slept 14 h and lost at most 8% (100 to 92%). Still open: check an external monitor after
      wake; if it breaks, remove the kernel param. Optional later: suspend-then-hibernate (needs disk swap, only zram
      today).
- [ ] Undervolt on Linux (`services.undervolt`, -80 mV core and cache, hosts/dell-g5): applies at boot and after
      S3 wake (checked 2026-12-01, OC mailbox read shows `f5c00000`). Watch a few days for freezes or MCE errors
      (`journalctl -k | grep -i mce`). 2026-12-02: no MCE since 2026-11-30, several S3 wakes, all
      reapplied (the kernel's "Write to unrecognized MSR 0x150" line is only a notice). Later: try -100 mV with `~/projects/powermonkey/uv-bench.sh <label>`
      (60 s stress-ng on 6 threads, results in `results.tsv` next to it). Baseline 2026-11-30 on AC: stock
      84/89 °C, -80 mV 74/77 °C avg/peak, same 3999 MHz, throughput within noise.
- [ ] Move everything possible to Proton, mainly mail: Proton Mail as the main address, then change the email on
      every account tied to the old Gmail address (Proton Pass lists them), forward the old address meanwhile.
      Unknown: which Proton plan, and whether a custom domain is wanted.
- [ ] Maybe much later: an offsite (cloud) restic copy. Not wanted for now (2026-11-30).
- [ ] Delete the full T7 copy `~/t7-backup-2026-11-09` (368 GB) and `~/t7-cleanup` once nothing is missing
      on the reorganized drive, and only after the moved T7 data is on Windows and in a verified restic backup (see
      the restic item); until then this is its only other copy. `Games\Saves` and `Games\Emulators` are no longer on the drive: they were moved to
      `C:\my_files\games\saves\old-pc` and `C:\my_files\games\emulators` on 2026-11-23 (every file checked by
      SHA-256 before deleting), so count them as present. The same holds for `Music - song ideas\Ableton User Library`
      (now in `Documents\Ableton\User Library`) and `muzica mea\Samples` (now in `C:\my_files\music\samples`).
      `Music - song ideas\FL Studio and plugin data` was deleted on purpose (FL 12 factory content and installer
      leftovers, nothing of the user's), and so was `Misc\Old PC\old-windows-configs` (caches, logs, no stored
      credentials).
- [ ] Backups with restic into one repo on the T7. Only part of the T7 data is on Windows so far (2026-11-23, see
      the delete item above); the rest, about 300 GB, moves in the first Windows item. The Linux side (paths,
      excludes, repo on the T7, timer) does not depend on that move and can be written now; the Windows paths and
      the first full backup wait for it. Measured 2026-11-23, about 65-75 GB before compression, plus about
      9 GB for `my_files\games\emulators` (ROMs and ISOs now only on C:), so about 370-380 GB once the 300 GB is
      on Windows; fits the 1 TB T7:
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
      Layout (decided 2026-11-30): one restic repo on the T7 for Windows and Linux, no second SSD, no cloud.
      The data that exists only on the T7 (Movies, Family, Phone backups, Japanese, Documents and the rest, about
      300 GB) moves to its Windows locations (see the Windows item), so the T7 ends up holding only the repo. Order:
      move on Windows, verify on Linux against `~/t7-backup-2026-11-09`, set up restic, first backup plus a test
      restore, then wipe the old files on the T7 and delete `~/t7-backup-*` and `~/t7-cleanup`.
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

Old Samsung phone:

- [ ] Install an open source Android (LineageOS or another custom ROM). Unknown: the model, so which ROMs support
      it; check its codename on the LineageOS and XDA device lists first.

## Anki

- [ ] English deck from the dictionary bookmarks: 458 words and phrases (2020-10 to 2026-11), exported 2026-12-02 from
      Livio's English Dictionary - Offline as `~/Downloads/Telegram Desktop/dict_en_US.bookmarks` (gzip; after two
      header lines JSON, `bookmarks` holds `en_US|<word>|<unix time>`). Decided 2026-12-02:
      - Fields: word, IPA, word audio, part of speech, short definition in English only (fluent, these are rare
        words), example sentence with audio. Recognition cards (word to meaning) only; plus an optional "Use"
        field: filled in for a word, Anki adds a cloze card for it (conditional template).
      - Sources and script in `~/projects/anki/`; the deck goes into Anki by `.apkg` import (or AnkiConnect),
        never by editing `collection.anki2`. Note GUIDs come from the word, so a re-run after a new bookmark
        export adds new words and updates old ones while keeping the review history.
      Sources (tested 2026-12-02 on 30 sample words): Wiktionary through kaikki.org per-word JSONL
      (`https://kaikki.org/dictionary/English/meaning/<w[0]>/<w[:2]>/<w>.jsonl`, needs a non-Python User-Agent)
      found 30/30, IPA 24/30, a human word recording 27/30, a short example 16/30. Its first sense is often the
      wrong or literal one (red herring, bender, besotted), so the meaning the word was looked up for gets picked
      per word, with a short definition and a natural example sentence written where Wiktionary has none.
      Audio: Wiktionary recordings for the word, TTS for sentences and missing words (edge-tts neural voices, or
      Piper offline). Next: the script, then a review of the picked senses, build and import.
- [ ] Old decks deleted 2026-12-02 (German Goethe A1/A2, A Frequency Dictionary of Dutch; collection now empty).
      Left to do in Anki: Tools, Check Media, Delete Unused (744 MB, 22k files), and delete the four unused note
      types (Goethe Vocab List, Audio Lang, A Frequency Dictionary of Dutch v2, Basic (and reversed card)-75aea).
      Synced through AnkiWeb with AnkiDroid and Anki on Windows: sync from Linux first; if Anki asks for a full
      sync, choose upload on Linux, then download on Windows and AnkiDroid, or the old decks come back.
- [ ] Dutch learning regimen. The full directions (routine, Anki settings, content list) live in
      `~/projects/anki/dutch/REGIMEN.md`; deck cleanup plan in `PLAN.md` next to it. Decided 2026-12-02:
      - Level A1 to A2: knew the first ~2000 words of the old frequency deck, but cannot follow or speak on the
        fly. Goal: understand and communicate ok-ish, no deadline. Often in Belgium (several months a year, Dutch
        speakers around then; none at home now).
      - Time: Anki in spare moments on the phone (AnkiDroid instead of scrolling), every day but lighter on
        weekends; plus 30 minutes of everything else (content, mining), Monday to Friday.
      - Limits by card count, not time: 15 new cards a day, maximum reviews 200 a day (high, so nothing piles
        up), Easy Days Saturday and Sunday "Reduced" for fewer weekend reviews. Anki has no per-weekday new-card
        limit: on weekends optionally set "Today only" to about 5 new cards.
      - Flemish focus (stays in Gent, rarely in the Netherlands): deck audio with an `nl-BE` voice, Flemish
        content (VRT MAX, Karrewiet, Flemish podcasts). Writing and grammar are standard Dutch.
      - Method: input-based (understanding content just above the level) as the centre, Anki as support
        (15 to 20 minutes), grammar only as reference, speaking practice in Belgium.
      - Deck: start from the old ready-made frequency deck, comb it and delete unsalvageable cards, improve the
        rest (nouns with de/het, word audio, example sentence with audio, irregular verb forms). Source: Anki's
        backup `~/.local/share/Anki2/User 1/backups/backup-2026-12-02-21.33.56.colpkg` still holds "A Frequency
        Dictionary of Dutch" (without media), or the shared deck on AnkiWeb.
      - Card layout decided: recognition card for every word, listening card present but switched off, no
        production card (details in REGIMEN.md). Voice: pick from the nl_BE samples (nathalie, rdh).
      - Later: sentence-mining flows (cards from own content, scripts that add them automatically, OCR for
        screenshots and the like). Refine the design before building; start once the Core part of the deck is through (about 2 months), not
        after the whole deck.
      - Old deck checked 2026-12-02 (extracted from the backup into the session scratchpad): 5838 notes in six
        lists (Core 943, General 2004, Newspapers 1129, Fiction 1084, Web 523, Spoken 155), 5088 distinct words
        (723 in more than one list). Fields: rank, word, part of speech with de/het, definition, Dutch example,
        English translation, frequency, audio refs (the audio files were deleted with the unused media; they get
        regenerated with a Flemish voice). Few real defects: duplicates across lists, 34 sentences over 25
        words, some thin definitions ("volwaardig" = "full").
      - Interests for content (2026-12-02): news (long-form podcast preferred), IT (likes Awesome; lighter is
        fine), music (midwest emo, hardcore, DnB, jungle), documentaries (history, politics, personalities).
        Starter list: Karrewiet (Ketnet, daily kids news, A2), Het Kwartier (VRT NWS, daily 15 min, three
        stories), Onder ons: politiek (VRT NWS), Het verhaal van Vlaanderen (VRT MAX, 10 x 50 min history),
        Amenra and De Doorn (Flemish lyrics, heavy). No Dutch-language IT channel found yet. Generic
      starting settings (research 2026-12-02): FSRS on, desired retention 0.85 to 0.90, Optimize after about a
      thousand reviews, 10 to 15 new cards a day, maximum reviews high, one learning step of 10 to 30 minutes.
