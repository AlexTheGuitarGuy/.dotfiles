# TODO

Personal open tasks. Work tasks live in the work repo.

## Windows

- [ ] Move to LibreWolf: follow `modules/home-manager/librewolf/README.md`, section "Windows setup" (install,
      `windows.ps1`, sync sign-in, Tridactyl without new tab, per-extension settings, set as default browser).
- [ ] Samsung T7: move game saves into Windows and hook them into Ludusavi (`Games\Saves\<game>`, emulators
      in `Games\Emulators`: BizHawk, PCSX2, PSP). List what else of the Windows setup should take part.
- [ ] Samsung T7: move music production data into the DAW locations (`Music - song ideas\Ableton User Library`,
      `FL Studio and plugin data`, `muzica mea\Samples`).
- [ ] Samsung T7: delete `Misc\Old PC\old-windows-configs` or rotate what is in it (`.aws`, `.azure`,
      `.1password`, `.docker` from the old PC).
- [ ] Delete the old WSL disks in `C:\my_files\code\other-systems\WSL` (85 GB: `ext4.vhdx` last used 2025-01,
      `Debian.tar` 2024-09, `NixOS\ext4.vhdx` 2024-11, `nixos-wsl.tar.gz`). Everything only they held is saved in
      `~/Documents/archive/wsl-rescue-2026-11-23.tar.zst` on Linux (checked 2026-11-23: 29 repos with 15 stash
      lists, uncommitted changes, unpushed branches `193-test` and `test`, old dotfiles, SSH keys, `.ssh/config`,
      shell histories). Left out on purpose: `node_modules`, tool caches, DFS dev DB data, OSRM map data, installers.
      Checked on Windows 2026-11-23: no distro uses the folder (only `docker-desktop`, stored in AppData), so no
      `wsl --unregister` is needed. `Debian.tar` holds real data (`~/projects/nest/DFS/*` and `monorepo/eldwise`
      repos, `.dotfiles`, `ssh-keys`, `.ssh`, `.aws`, `.azure`, shell histories); `nixos-wsl.tar.gz` is only the
      stock NixOS-WSL image. Before deleting, prove on Linux that the archive covers all four files: mount
      `/dev/sda2` read-only, open each `ext4.vhdx` read-only (`qemu-nbd -r`, then `mount -o ro,noload`), and for
      every repo and home file in them and in `Debian.tar` check that it is in the archive or already pushed. Then
      delete the folder (from Linux with a read-write mount, or on the next Windows boot).
- [ ] Kensington SlimBlade Pro firmware V4.49 (fixes unstable cursor, Windows only): trackball switch to OFF
      (centre), connect with the USB-C cable, run
      https://www.kensington.com/siteassets/product-support/kensington-slimblad-support-page/kensington-slimblade-pro-v4.49_1678403906.exe,
      click Update, wait for "Success" (up to 5 min, do not unplug).

## Linux

- [ ] Delete the full T7 copy `~/t7-backup-2026-11-09` (368 GB) and `~/t7-cleanup` once nothing is missing
      on the reorganized drive.
- [ ] Backups with restic onto the old Kubuntu 970 EVO (wipes that disk). The disk is not in the laptop and not
      at hand (2026-11-20); continue once it is connected. Alternative: a cloud repo (offsite, works without it).
      Do the Windows T7 tasks first, so the Windows data is in its final place. Measured 2026-11-23, about
      65-75 GB before compression:
      - Linux, about 30 GB: `~` without `t7-backup-*`, `t7-cleanup`, `.cache`, `.npm`, `.local/share/pnpm`,
        `.local/share/Steam`, `.minikube`, Trash, and `node_modules`, `dist`, `.nx`, `coverage` under `projects`.
        Keep `.git` and `.excluded/`. Five repos have no remote (`univer/asociatie-app`, `go/http_postgres_server`,
        `minecraft_mods/skinwalker`, `monorepo/ang2.0`, `python/deepsek-test`).
      - Windows, about 40 GB, from Linux via a read-only mount of `/dev/sda2` (ntfs3): `Users\Alex` without
        `AppData\Local`; `my_files` with `music\projects`, `samples`, `libraries`, `music\learn\songs` and `unmixed`
        (own Transcribe files), `games\saves`, `games\ludusavi-backup`, `gamedev`, `images`, `books and docs`, `art`,
        `anki`, `hlam` (a dump of the old D: drive with bookmarks and unsaved notes).
      - Left out: WSL (`code\other-systems\WSL`, 85 GB, last used 2025-01: caches, OSRM map data and projects that
        all exist in `~/projects`), the guitar and sound design courses (20 GB), the Addictive Drums 2 installer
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

- [ ] IronFox uBlock filters: push from desktop LibreWolf to the cloud, pull on IronFox (may already be done).
